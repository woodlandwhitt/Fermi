class_name Answer
extends Node3D
## Chapter Seven. Everybody is standing in the yard, and Nell can do one of three things. Or a fourth, if nothing has ever heard her.
const C := -2.1                       # the cellar floor
const GAP := Vector2(5.2, 21.7)       # a place between her mother and her father. Those two face the house
const ROOM := Vector3(4.7, -2.07, 0.9)
const DESK := Vector3(5.08, -2.08, -0.95)
const RING := 3.1
const HUB := [[4.1, 9.3], [6.6, 9.0], [6.9, 12.2], [5.0, 12.6], [4.9, 15.2], [9.7, 16.9], [7.4, 18.0], [3.9, 17.0], [0.9, 17.0], [0.6, 13.4], [-1.9, 15.6], [0, 0], [1.9, 10.9]]
const ENDS := {"answer": "Answer", "silence": "Silence", "stand": "Stand", "listen": "Listen"}
var S: Node
var W: Node
var P: Node
var K: Node              # everybody
var H: Hush
var D: Deck
var F: Film              # for the parts where nobody is holding the camera
var her: Node3D
var n := 0
var job_b: StaticBody3D  # what there is to press next. The test presses this
var stage := ""
var calm_t := 0.0
var face_t := 0.0
var slack := 0.0
var told := false
var heat := 0.0          # how nearly it is through them
var ang := 0.0
var up := [0.0, 0.0]
var near_ := 0.0         # how nearly it has got to her, while she talks
var talking := false
var line := 0
var tx: AudioStreamPlayer3D
var tx_l: OmniLight3D
var maul: Node3D
var picks := {}
var mid := Vector3.ZERO  # between the two dishes
var todo: Array = []     # everything in the house that still makes a sound
var lead_t := 0.0
func wait(s: float) -> void: await S.wait(s)
func fr() -> void: await get_tree().physics_frame
func dt() -> float: return get_physics_process_delta_time() * (20.0 if Game.test else 1.0)
func goal(t: String) -> void: Game.objective.emit(t)
func out(f: float, t: float) -> void: await Game.hud.fade(f, t)
func job(p: Vector3, s: Vector3, prompt: String) -> void:
	n += 1; var f := "last_%d" % n; Game.flags.erase(f); job_b = W.box_body(p, s); job_b.collision_layer = 6; W.act_on(job_b, prompt, func(): Game.set_flag(f)); await Game.until(f); if is_instance_valid(job_b): job_b.queue_free()
	job_b = null
## Everybody moves in the moment your eyes are shut.
func blink(f: Callable) -> void: Game.hud.black.color = Color(0, 0, 0, 1); await get_tree().process_frame; f.call(); await wait(0.13); Game.hud.black.color.a = 0.0
func set_up() -> void: S = get_parent(); W = S.W; P = S.P; K = S.crowd; H = S.hush; F = Film.new(S.get_parent()); add_child(F); _dawn()
func run() -> void:
	set_up(); await _turned(); await _yard(); await _tape(); var e := ""
	while e == "":
		var q: String = await _choose(); stage = q
		match q:
			"answer": await _answer(); e = q
			"silence": await _silence(); e = q
			"listen": await _listen(); e = q
			"stand": if await _stand(): e = q
	await _end(e)
func _exit_tree() -> void:
	if P and is_instance_valid(P): P.deck = null; P.among = false; P.stiff = 0.0; P.zoom = 1.0; P.idle = false; P.pos_hold = Vector3.INF
	for k in Snd.gone: Snd.gone[k] = 0.0
	Snd.still = false; Snd.hush_goal = 0.0
func quiet() -> bool: return Game.tilts == 0     # the needle has never once been in the red
# ---------------------------------------------------------------- the yard
func _dawn() -> void:
	W.set_tod("dawn"); W.fog_mul = 1.5; W._apply(); W.set_power(true); for k in W.lamps: W.lamps[k].on = k in ["listen", "cellar", "foot"]; W._lamp(k)
	W.unbolt(); W.homestead.buzz.visible = true; W.homestead.buzz._sit("porch"); W.set_photo(3); for i in 2: W.aim_dish(i, 1.0)
	Snd.still = false; Snd.wind_max = 0.6; Snd.insects = 0.0; Snd.set_space("yard", true); K.setup(); K.visible = true; K.mode = "off"; mid = (W.things.dish[0].n.global_position + W.things.dish[1].n.global_position) / 2.0
	her = load("res://scripts/crowd.gd").make("ruth"); W.add_child(her); D = Deck.new(); P.cam.add_child(D); P.deck = D; D.on = true; D.drop = 0.34; D.position.y = -0.6; P.light_on = false; P.crouching = false
func an(q: Node3D) -> AnimationPlayer: return q.find_children("*", "AnimationPlayer", true, false)[0]
func put(i: int, x: float, z: float, to: Vector3, pose: String) -> void: K.place(i, x, z, atan2(to.x - x, to.z - z)); K.pose(i, pose)
func stand_her(x: float, z: float, to: Vector3, pose: String) -> void: her.position = W.on(x, z); her.rotation.y = atan2(to.x - x, to.z - z); an(her).play(pose, 0.0); her.reset_physics_interpolation()
func start_at() -> Vector3: var T: Vector3 = W.things.tree; return W.on(T.x - 2.1, T.z + 2.3, 0.05)
## All of them, all round her, on the side that isn't the tree.
func _round(pose: String) -> void:
	var me := start_at()
	var q := func(a: float, r: float) -> Vector2: return Vector2(me.x - cos(deg_to_rad(a)) * r, me.z + sin(deg_to_rad(a)) * r)
	var v: Vector2 = q.call(0.0, 1.45); stand_her(v.x, v.y, me, pose)
	var L := [[-36, 1.9], [-54, 2.6], [-72, 1.9], [-90, 2.5], [-107, 1.9], [90, 1.9], [108, 2.5], [-9, 2.7], [10, 2.8], [30, 2.7], [-27, 2.9], [20, 1.7], [-19, 1.7]]; for i in 13: v = q.call(L[i][0], L[i][1]); put(i, v.x, v.y, me, pose)
func _hub() -> void:   # where they stand for the rest of it. Everybody faces the tree, except for two
	var T: Vector3 = W.things.tree; for i in 13: if i != 11: put(i, HUB[i][0], HUB[i][1], T, ["stand", "stand_b", "stand_c"][i % 3])
	_pair()
func _pair() -> void: var h := Vector3(-1.6, 0, 3.0); stand_her(GAP.x - 0.95, GAP.y - 0.05, h, "stand"); put(11, GAP.x + 0.95, GAP.y - 0.05, h, "stand_b")
func _turned() -> void:
	stage = "ring"; var me := start_at(); H.stop(); Game.hud.black.color = Color(0, 0, 0, 1); var cp := func(): P.put(me, 90.0, 2.0); P.pos_hold = me; H.visible = false; _round("hush"); Snd.hush_goal = 0.0; slack = 0.0
	S.checkpoint(cp); cp.call(); _round("stare"); P.freeze = false; Game.cine = false; Game.hud.show_game(true); Game.hud.set_obj(""); Snd.fear = 0.5; await wait(1.3); Game.hud.black.color.a = 0.0; await wait(2.7)
	await blink(func(): _round("hush")); Snd.ui("cloth", -18.0, 0.7, "SFX"); await wait(1.9)
	while not await _past(me): while S.dying: await fr()
	P.pos_hold = Vector3.INF; Game.hud.urge = false; await wait(0.8); await blink(_hub); D.drop = 0.055; Game.hud.title("Answer", "Chapter Seven", 2.6); await wait(1.2)
## It comes up out of the ground behind her and goes by, close enough to touch. Nobody in the yard is breathing.
func _past(me: Vector3) -> bool:
	var back: Vector3 = me + Vector3(1.9, 0, 0.9); slack = 0.0; Snd.at("scrape_1", back, 0.0, 16.0, 0.6); await wait(0.9); Snd.at("bone_2", back + Vector3.UP * 2, 1.0, 16.0, 0.6); Game.toast.emit("Hold your breath."); Game.hud.urge = true
	H.position = W.on(back.x, back.z); H.yaw = -PI / 2; H.rotation.y = H.yaw; H.visible = true; H.heed.active = true; H.heed.want = 0.0; H.breath.stream_paused = false; H.an.play("idle_out", 0.0); H.reset_physics_interpolation(); Snd.hush_goal = 0.55; await wait(1.5); if S.dying: return false
	if not await move([Vector3(me.x - 0.55, 0, me.z + 1.15)], 0.95, "walk_out", true): return false
	H._play("listen"); var t := 0.0; var y := atan2(me.x - H.position.x, me.z - H.position.z); 
	while t < 2.0:
		t += dt(); H.yaw = lerp_angle(H.yaw, y, 0.05); H.rotation.y = H.yaw; if not _breath(): return false
		await fr()
	if not await move([Vector3(me.x - 2.0, 0, me.z + 2.4), Vector3(2.4, 0, 15.0), Vector3(-6.0, 0, 12.5)] if not Game.test else [Vector3(-6.0, 0, 12.5)], 1.25, "walk_out", true): return false
	return true
func _breath() -> bool:
	var d := H.position.distance_to(P.global_position); Snd.hush_goal = smoothstep(9.0, 1.8, d); Snd.fear = smoothstep(9.0, 2.0, d); if d > 5.0: Game.hud.urge = false
	if d < 2.2 and not P.holding and not Game.test: slack += get_physics_process_delta_time(); if slack > 0.5: S.die("hush"); return false
	return not S.dying
## Walks it somewhere by hand. Points with no height are on the ground.
func move(pts: Array, sp: float, a: String, rule := false) -> bool:
	var st := 0.0
	for q: Vector3 in pts:
		while true:
			var v: Vector3 = q - H.position; v.y = 0.0; var l := v.length(); if l < 0.1: break
			var d := dt(); H._play(a, clampf(sp / (1.25 if a != "charge" else 3.4), 0.55, 1.9)); H.yaw = lerp_angle(H.yaw, atan2(v.x, v.z), 1.0 - exp(-d * 4.5)); H.rotation.y = H.yaw; H.position += v / l * minf(l, sp * d); H.position.y = W.ground(H.position.x, H.position.z) if q.y == 0.0 else lerpf(H.position.y, q.y, 1.0 - exp(-d * 5.0))
			st += sp * d; if st > 1.35: st = 0.0; Snd.at("step_leaves_%d" % (randi() % 7) if q.y == 0.0 else "bone_%d" % (randi() % 6), H.position, -9.0, 14.0, randf_range(0.5, 0.7), "Hush")
			if rule and not _breath(): return false
			await fr()
	return true
func _below() -> bool: var p: Vector3 = P.global_position; return p.y < -1.4 and p.x > 0.75 and p.z < 2.9
func _outside() -> bool: return W.space_at(P.global_position + Vector3(0, 0.8, 0)) in ["yard", "field"]
func _yard() -> void:
	stage = "yard"; var me := start_at(); var cp := func(): _hub(); D.drop = 0.055; P.pos_hold = Vector3.INF; P.put(me, 90.0, 2.0); _it(Vector3(-6.0, 0, 12.5))
	S.checkpoint(cp); _it(Vector3(-6.0, 0, 12.5)); goal("Get down to the listening room"); await wait(2.6); Game.toast.emit("Stand close to one of them and keep still. It can't tell you apart." if not quiet() else "It hasn't heard you. Not once, all night.")
	while not _below(): await fr()
	H.stop()
func _it(p: Vector3) -> void:   # it only walks the yard if it knows there is somebody to look for
	if quiet(): H.stop(); _lean()
	else: H.start(W.on(p.x, p.z), "yard")
func _lean() -> void:   # its head against the trunk, the way he used to
	var T: Vector3 = W.things.tree; H.position = W.on(T.x - 1.75, T.z + 1.55); H.yaw = atan2(T.x - H.position.x, T.z - H.position.z); H.rotation.y = H.yaw; H.visible = true; H.heed.active = true; H.heed.want = 0.0; H.heed.tilt = 0.5; H._play("idle_out"); H.reset_physics_interpolation()
func _physics_process(d: float) -> void:
	if her == null or not is_instance_valid(her) or stage in ["", "ring", "after", "house", "film"]: return
	var v := Vector2(P.velocity.x, P.velocity.z).length(); calm_t = calm_t + d if v < 0.2 else 0.0; var near := her.position.distance_to(P.global_position) if her.visible else 99.0; for q in K.people: if q.act: near = minf(near, q.p.distance_to(P.global_position))
	P.among = near < 1.4 and calm_t > 0.4 and _outside() and not stage in ["answer", "silence"]
	if P.among and not told and H.st != Hush.OFF and H.position.distance_to(P.global_position) < 8.0: told = true; Game.toast.emit("It can't tell you from them.")
	if stage in ["yard", "tape", "choose"]: _faces(d)
## They look round at you when it is about, and only while you aren't watching them.
func _faces(d: float) -> void:
	face_t -= d; if face_t > 0.0: return
	face_t = 0.3; var T: Vector3 = W.things.tree; var it: bool = H.st != Hush.OFF and H.position.distance_to(P.global_position) < 11.0
	for i in 13:
		if i == 11: continue
		var q: Dictionary = K.people[i]; if not q.act or K.lit(q.p): continue
		var me: bool = it and q.p.distance_to(P.global_position) < 6.5; var to: Vector3 = P.global_position if me else T; var a: String = "hush" if me else ["stand", "stand_b", "stand_c"][i % 3]; q.y = atan2(to.x - q.p.x, to.z - q.p.z); q.n.rotation.y = q.y; if q.a.assigned_animation != a: q.a.play(a, 0.0)
		q.n.reset_physics_interpolation()
# ---------------------------------------------------------------- what he couldn't decide
func _tape() -> void:
	stage = "tape"; var cp := func(): P.put(ROOM, 0.0); H.stop(); if stage != "answer": _hub()
	S.checkpoint(cp); _tally(); var t: Node3D = W.things.nagra2; t.set_meta("prompt", "A tape marked Nell"); W.act_on(t, "A tape marked Nell", func(): Game.set_flag("play_tape7")); goal("There's a tape with your name on it"); _above(); await S._tape("play_tape7", "tape7", t); Game.set_flag("heard7"); await wait(0.8)
func _tally() -> void:   # somebody has been keeping it up to date
	for b in W.find_children("*", "StaticBody3D", true, false): if b.global_position.distance_to(Vector3(2.15, C + 1.35, -3.482)) < 0.1: b.set_meta("act", func(): Snd.ui("paper", -6.0); Game.hud.read("Tally", "1.  Ruth\n2.  Hunter, orange vest\n3.  Man from the gas company\n4.  Lady who reads the meter\n5.  Hunter's brother, came looking\n6.  Boy with the headphones\n7.  Surveyor\n8.  Surveyor's wife\n9.  Preacher\n10. Man who sold the photographs\n11. Deputy\n\n12. Me.\n\n13. Dale\n\n14."))
func _above() -> void:   # while he talks, something walks across the floor upstairs, and stops over her
	await Game.until("play_tape7"); await wait(7.0); var a := Vector3(0.4, 0.5, -3.0); 
	for i in 9:
		if Game.flag("heard7"): return
		var k := i / 8.0; var p := a.lerp(P.global_position * Vector3(1, 0, 1) + Vector3(0, 0.5, 0), k); Snd.at("above_%d" % (i % 4), p, 2.0, 16.0, 0.8); await wait(0.95)
	W.flicker("listen", 0.8)
func _choose() -> String:
	stage = "choose"; picks.clear(); for k in ENDS: Game.flags.erase("pick_" + k)
	goal("Put the crystal back.  Break the dishes.  Or go and stand with them"); S.checkpoint(func(): P.put(ROOM, 0.0); H.stop(); _hub())
	var add := func(k: String, p: Vector3, s: Vector3, t: String): var b: StaticBody3D = W.box_body(p, s); b.collision_layer = 6; W.act_on(b, t, func(): Game.set_flag("pick_" + k)); picks[k] = b
	add.call("answer", Vector3(6.02, C + 0.84, -1.05), Vector3(0.44, 0.40, 0.46), "Put the crystal back"); if maul == null: maul = _maul(); W.add_child(maul); maul.position = W.on(5.75, 16.95, 0.0); maul.rotation_degrees = Vector3(0, 30, -13)
	add.call("silence", W.on(5.75, 16.95, 0.5), Vector3(0.5, 1.1, 0.5), "Break the dishes"); add.call("stand", W.on(GAP.x, GAP.y, 0.9), Vector3(0.9, 1.8, 0.6), "Stand between them"); var r := ""; var hint := false
	while r == "":
		await fr(); if S.dying: continue
		if quiet():
			if not picks.has("listen"): _lean(); add.call("listen", H.position + Vector3(0, 1.3, 0), Vector3(1.1, 2.6, 1.1), "Listen")
			if not hint and _outside(): hint = true; Game.toast.emit("It hasn't heard you. Not once, all night.")
			var d := H.position.distance_to(P.global_position); Snd.hush_goal = 0.5 * smoothstep(9.0, 2.0, d) if P.global_position.y > -1.9 and _outside() else 0.0; H.visible = true
		else:
			if picks.has("listen"): picks.listen.queue_free(); picks.erase("listen")
			if _outside() and H.st == Hush.OFF: H.start(W.on(-9.0, 13.0) if P.global_position.x > -1.0 else W.on(8.0, 20.0), "yard")
			elif _below() and H.st != Hush.OFF: H.stop()
		for k in ENDS: if Game.flag("pick_" + k): r = k
	for k in picks: if is_instance_valid(picks[k]): picks[k].queue_free()
	picks.clear(); H.stop(); Snd.hush_goal = 0.0; P.among = false; return r
func _maul() -> Node3D:
	var o := Node3D.new(); var wd := Mats.surface("beam"); var ir := Mats.plain(Color(0.20, 0.19, 0.185), 0.55, 0.75); var c := CylinderMesh.new(); c.top_radius = 0.017; c.bottom_radius = 0.021; c.height = 0.86; c.radial_segments = 10; var m := MeshInstance3D.new(); m.mesh = c; m.material_override = wd; o.add_child(m); m.position.y = 0.43
	var h := CylinderMesh.new(); h.top_radius = 0.046; h.bottom_radius = 0.046; h.height = 0.19; h.radial_segments = 8; var k := MeshInstance3D.new(); k.mesh = h; k.material_override = ir; o.add_child(k); k.position.y = 0.83; k.rotation_degrees.x = 90.0; return o
# ---------------------------------------------------------------- ANSWER
## They have closed round the dishes, facing out.
func _close_round() -> void:
	for i in 13: var a := TAU * (i + 0.5) / 13.0; var x := mid.x + sin(a) * RING; var z := mid.z + cos(a) * RING; put(i, x, z, Vector3(x * 2.0 - mid.x, 0, z * 2.0 - mid.z), ["stand", "stand_b", "stare"][i % 3])
	stand_her(5.6, 9.4, mid, "stand"); heat = 0.0; H.st = Hush.OFF; H.position = W.on(-1.0, 16.5); H.yaw = PI / 2; H.rotation.y = H.yaw; H.visible = true; H.heed.active = true; H.heed.tilt = 0.0; H.an.play("idle_out", 0.0); H.reset_physics_interpolation(); ang = -PI / 2
func _answer() -> void:
	stage = "answer"; Game.take("crystal"); var g := Sink.crystal(); W.add_child(g); g.position = Vector3(6.02, C + 0.634 + 0.26, -1.05); Snd.at("glass_tap", g.position, -4.0); await wait(0.5); Snd.at("tx_on", g.position, 4.0, 14.0); W.flicker("listen", 1.4)
	tx_l = OmniLight3D.new(); W.add_child(tx_l); tx_l.position = Vector3(5.72, C + 0.92, -1.05); tx_l.light_color = Color(1.0, 0.52, 0.22); tx_l.omni_range = 2.6; tx_l.light_energy = 0.0; create_tween().tween_property(tx_l, "light_energy", 0.9, 2.6); await wait(2.9); tx = Snd.loop_at("tx", g, 6.0, 9.0)
	_close_round(); goal("Turn both dishes up to the sky"); var cp := func(): P.put(ROOM, 180.0); _close_round(); Snd.hush_goal = 0.0
	S.checkpoint(cp); await _dishes(); goal("Go down and talk"); while not _below(): _stuck(get_physics_process_delta_time(), 0.0); await fr()
	await _talk(); await _after()
func _dishes() -> void:
	var sq := 0.0; var said := false; up = [0.0, 0.0]; for i in 2: W.things.dish[i].done = false
	while up[0] < 1.0 or up[1] < 1.0:
		var d := get_physics_process_delta_time(); if Game.test: d = 0.25
		if S.dying: heat = 0.0; await fr(); continue
		var work := false; var in_: bool = Vector2(P.global_position.x - mid.x, P.global_position.z - mid.z).length() < RING + 0.9
		for i in 2:
			var q: Dictionary = W.things.dish[i]; if up[i] >= 1.0: continue
			var h: bool = P.use_held or Input.is_action_pressed("use"); if h and P.global_position.distance_to(q.n.global_position) < 2.3 and P.target in [q.box, q.b] and not Game.busy or Game.test:
				work = true; up[i] = minf(1.0, up[i] + d / 7.0); W.aim_dish(i, 1.0 - up[i]); sq -= d; if sq <= 0.0: sq = 1.5; Snd.at(["crank", "crank_b"][i], q.n.global_position + Vector3.UP * 1.5, 0.0, 34.0, randf_range(0.9, 1.05)); Game.make_noise(q.n.global_position, 26.0, "crank")
				if up[i] >= 1.0: Snd.at("breaker", q.n.global_position + Vector3.UP * 1.6, -4.0, 20.0, 1.4)
		heat = clampf(heat + d * (0.17 if work else -0.26), 0.0, 1.0) if not Game.test else 0.4
		if heat > 0.5 and not said: said = true; Game.toast.emit("They're holding it back. Stop when the needle drops.")
		_stuck(d, heat); if heat >= 1.0 and in_ and not S.dying: S.die("hush")
		await fr()
	Snd.hush_goal = 0.0; heat = 0.0
## It goes round the outside of them, towards whoever is making that noise.
func _stuck(d: float, h: float) -> void:
	var to: Vector3 = P.global_position - mid; var in_ := Vector2(to.x, to.z).length() < RING + 0.9; var want := atan2(to.x, to.z) if in_ and Vector2(to.x, to.z).length() > 0.3 else -PI / 2; ang = rotate_toward(ang, want, d * 0.55)
	var R := lerpf(5.6, RING + 0.45, h) if in_ else 6.4; var g: Vector3 = W.on(mid.x + sin(ang) * R, mid.z + cos(ang) * R); var v := g - H.position; v.y = 0.0; var l := v.length(); var sp := 1.3 + 2.2 * h; if l > 0.06: H.position = W.squeeze(H.position, H.position + v / l * minf(l, sp * d), 0.3); H.position.y = W.ground(H.position.x, H.position.z)
	H.yaw = lerp_angle(H.yaw, atan2(mid.x - H.position.x, mid.z - H.position.z), 1.0 - exp(-d * 4.0)); H.rotation.y = H.yaw; H._play("walk_out" if l > 0.35 and h < 0.55 else ("charge" if h > 0.72 else ("listen" if h > 0.35 else "idle_out")), 0.8); Snd.hush_goal = h * 0.95 if in_ else 0.0; Snd.fear = h
	for i in 13: var q: Dictionary = K.people[i]; var a: String = "lean" if h > 0.3 and q.p.distance_to(H.position) < 1.7 else ["stand", "stand_b", "stare"][i % 3]; if q.a.assigned_animation != a: q.a.play(a, 0.25)
const SPEECH := ["n701", "n702", "n703", "n704", "n705", "n706", "n707"]
## The last thing the button does. All night you have held it to open doors and turn cranks. Hold it, and she talks.
func _talk() -> void:
	Snd.hush_goal = 0.0; var mic := _mic(); var cp := func(): P.put(ROOM, 180.0); H.visible = false
	S.checkpoint(cp); await job(Vector3(5.66, C + 0.80, -0.95), Vector3(0.34, 0.40, 0.5), "Talk"); goal(""); P.put(DESK, -90.0, -24.0); P.pos_hold = DESK; P.idle = true; P.crouching = false; D.worn = false; D.on = false; var hold: StaticBody3D = W.box_body(Vector3(5.60, C + 1.0, -0.95), Vector3(0.1, 1.1, 1.6)); hold.collision_layer = 6; W.act_on(hold, "Hold to talk", func(): pass)
	var total := 0.0; for l in SPEECH: total += F.secs(l) + 0.5
	near_ = 0.0; line = 0; stage = "talk"; H.visible = false; var left := 0.0; var gap := 0.0; var live := false; var sh := Snd.loop_at("static", mic, -22.0, 3.0); await wait(0.6); Game.toast.emit("Hold the button down, and talk.")
	while line < SPEECH.size() or live:
		var d := get_process_delta_time() * (30.0 if Game.test else 1.0); var press: bool = P.use_held or Input.is_action_pressed("use") or Game.test
		if press != talking: talking = press; Snd.at("switch", mic.global_position, -6.0, 8.0, 1.3 if press else 1.0); mic.get_meta("lamp").visible = press
		if press and not live and gap <= 0.0:
			live = true; left = F.secs(SPEECH[line]); var w: Array = Game.lines[SPEECH[line]]; Snd.voice.stream = Snd._load("voice/" + SPEECH[line]); Snd.voice.volume_db = 3.0; Game.subtitle.emit("Nell", w[1], left + 0.4)
			if not Snd.mute: Snd.voice.play()
		if live:
			Snd.voice.stream_paused = not press
			if press: left -= d; near_ = minf(1.0, near_ + d / total); Game.hud.meter.level = maxf(Game.hud.meter.level, 0.62 + 0.42 * absf(sin(left * 7.0)) * absf(sin(left * 2.3))); Snd.talking = 0.2
			else: Game.hud.sub_t += d; Game.hud.sub_e -= d
			if left <= 0.0: live = false; line += 1; gap = 0.45
		else: gap -= d
		_coming(d, press); await get_tree().process_frame
	Snd.voice.stream_paused = false; P.idle = false; hold.queue_free(); sh.stop(); await _here(mic)
var doors_ := 0
## It is out in the yard when she starts. It comes in by the low door, and it only moves while there is something to come to.
func _coming(d: float, loud: bool) -> void:
	var k := near_; var cr: Door = W.doors.crawl; lead_t -= d * (1.0 if loud else 0.0)
	if k < 0.36:
		H.visible = false; if lead_t < 0.0: lead_t = lerpf(1.3, 0.95, k * 3.0); var p: Vector3 = Vector3(-1.0, -1.0, 16.0).lerp(Vector3(5.2, -1.6, 7.6), smoothstep(0.0, 0.26, k)) if k < 0.26 else Vector3(5.2, -1.6, lerpf(7.0, 4.0, (k - 0.26) / 0.10)); Snd.at("step_leaves_%d" % (randi() % 7) if k < 0.26 else ["scrape_0", "creak_2", "bone_1", "scrape_3"].pick_random(), p, 3.0, 26.0, 0.62)
		if k > 0.33 and doors_ == 0:
			doors_ = 1; if not cr.is_open: Snd.at("handle", cr.middle(), 3.0, 16.0, 0.8)
		return
	if doors_ < 2: doors_ = 2; if not cr.is_open: cr.toggle(true, false, true); W.flicker("listen", 1.2); H.position = Vector3(5.0, C, 3.5); H.yaw = PI; H.rotation.y = PI; H.reset_physics_interpolation()
	H.visible = true; var L := [Vector3(4.9, C, 3.4), Vector3(4.75, C, 1.9), Vector3(4.35, C, 0.6), Vector3(4.55, C, -0.35)]; var u := clampf((k - 0.40) / 0.58, 0.0, 1.0) * 3.0; var i := mini(int(u), 2); var g: Vector3 = (L[i] as Vector3).lerp(L[i + 1], u - i); var v := g - H.position; v.y = 0.0; var l := v.length()
	if loud and l > 0.01: H.position += v * minf(1.0, d * 2.5); H.yaw = lerp_angle(H.yaw, atan2(DESK.x - H.position.x, DESK.z - H.position.z), 1.0 - exp(-d * 2.0)); H._play("walk_in", 0.5)
	else: H._play("listen", 0.7)
	H.rotation.y = H.yaw; var near := smoothstep(0.38, 1.0, k); Snd.fear = near; Snd.hush_goal = 0.42 * near; W.lamps.listen.e = lerpf(1.55, 0.16, near); if lead_t < 0.0 and loud: lead_t = 2.1; Snd.at("bone_%d" % (randi() % 6), H.position, -2.0, 12.0, 0.6); if randf() < 0.4: W.flicker("listen", 0.25)
func _mic() -> Node3D:
	var b := Node3D.new(); W.add_child(b); b.position = Vector3(5.70, C + 0.634, -0.86); b.scale = Vector3.ONE * 1.5; var blk := Mats.plain(Color(0.05, 0.05, 0.05), 0.5); W.boxm(Vector3(0.10, 0.018, 0.10), Vector3(0, 0.009, 0), blk, b); W.boxm(Vector3(0.010, 0.15, 0.010), Vector3(0, 0.085, 0), Mats.plain(Color(0.5, 0.5, 0.48), 0.3, 0.9), b)
	var m := MeshInstance3D.new(); var c := CapsuleMesh.new(); c.radius = 0.026; c.height = 0.092; m.mesh = c; m.material_override = Mats.plain(Color(0.34, 0.34, 0.33), 0.35, 0.8); b.add_child(m); m.position = Vector3(-0.012, 0.185, 0); m.rotation_degrees.z = 62.0
	var l := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.006; s.height = 0.012; l.mesh = s; l.material_override = Mats.glow(Color(1, 0.06, 0.02), 7.0); b.add_child(l); l.position = Vector3(-0.036, 0.022, 0.03); l.visible = false; b.set_meta("lamp", l); return b
## Puts its head exactly there, and lets the rest of it follow.
func head_at(p: Vector3, to: Vector3) -> void:
	var sk: Skeleton3D = H.find_children("*", "Skeleton3D", true, false)[0]; var v := to - p; H.yaw = atan2(v.x, v.z); H.rotation.y = H.yaw; var h: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head")).origin; H.position += p - h
func _here(mic: Node3D) -> void:
	stage = "here"; await wait(0.9); var c: Transform3D = P.cam.global_transform; var side := c.basis.z * Vector3(1, 0, 1); H._play("idle_in", 0.3); H.heed.want = 0.0; Snd.at("bone_0", P.global_position + side.normalized() + Vector3.UP * 1.5, 0.0, 10.0, 0.5); Snd.hush_goal = 0.35; await wait(0.9); Snd.say("n708"); var t := 0.0; Game.cine = true; P.freeze = true; var y0: float = P.yaw; var x0: float = P.pitch; var T := 5.4 if not Game.test else 0.2
	while t < T:   # it comes in beside her, from behind, and listens to her mouth
		t += get_process_delta_time(); var k := smoothstep(0.2, 3.0, t); P.yaw = y0 + wrapf(-90.0 - y0, -180.0, 180.0) * smoothstep(0.0, 1.2, t); P.pitch = lerpf(x0, -6.0, smoothstep(0.0, 1.2, t)); P._aim(); var e: Vector3 = P.cam.global_position; var f: Vector3 = Vector3(1, 0, 0); var r := Vector3(0, 0, 1); head_at(e + r * lerpf(1.3, 0.40, k) + f * lerpf(-0.5, 0.50, k) + Vector3(0, lerpf(0.25, 0.02, k), 0), e + f * 0.1); Snd.fear = 1.0; await get_tree().process_frame
	Game.hud.black.color = Color(0, 0, 0, 1); if is_instance_valid(tx): tx.stop()
	Snd.ui("hit_a", -6.0, 0.55, "SFX"); Snd.shut_up(); Snd.hush = 1.0; Snd.hush_goal = 1.0; H.visible = false; mic.queue_free(); if tx_l: tx_l.visible = false
	W.lamps.listen.e = 1.55; P.pos_hold = Vector3.INF; await wait(3.4)
## Morning. All of them are awake.
func _after() -> void:
	stage = "after"; Snd.hush = 0.0; Snd.hush_goal = 0.0; Snd.fear = 0.0; await Game.hud.title("Fifty-one minutes later", "", 2.4, 46); W.set_tod("clear"); W.fog_mul = 0.3; W._apply(); W.homestead.buzz.visible = false; Snd.wind_max = 0.35; Snd.gone.day = 0.0; Game.hud.post.material.set_shader_parameter("drain", 0.06)
	var crowd = load("res://scripts/crowd.gd"); crowd.wake(her, "ruth"); for i in 13: crowd.wake(K.people[i].n, K.KIND[i])
	_place_awake(); var me: Vector3 = W.on(5.2, 7.9, 0.05)
	P.crouching = false; P.put(me, 180.0, 4.0); P.freeze = false; Game.cine = false; Snd.set_space("yard", true); S.checkpoint(func(): P.put(me, 180.0, 4.0)); await out(0.0, 4.5); await wait(2.2); await Snd.say("y11", K.people[12].n, 4.0); await wait(1.6); await Snd.say("y10", K.people[11].n, 5.0); await wait(0.6); goal("Go to your mother")
	var t := 0.0; while P.global_position.distance_to(her.position) > 4.2 and t < 60.0: t += get_physics_process_delta_time(); await fr()
	goal(""); var v: Vector3 = P.global_position - her.position; create_tween().tween_property(her, "rotation:y", her.rotation.y + wrapf(atan2(v.x, v.z) - her.rotation.y, -PI, PI), 0.8); await wait(0.5); await Snd.say("u20", her, 4.0); await wait(0.7); var hum := Snd.loop_at("hum", her, 3.0, 18.0); await wait(8.5); hum.stop(); await wait(0.5); await _sky_says()
func _place_awake() -> void:
	var dw := Vector3(5.2, 0, 7.9); stand_her(1.4, 13.2, dw, "stand_b"); var d0: Vector3 = W.things.dish[0].n.global_position; put(11, d0.x - 0.75, d0.z - 0.5, d0, "stand"); put(12, 7.6, 10.8, Vector3(40, 0, 30), "stand_b")
	var L := [[9.8, 14.6, 11.0, 15.2], [10.9, 15.3, 9.8, 14.6], [-2.2, 15.0, -1.2, 16.0], [-1.3, 16.2, -2.2, 15.0], [3.6, 17.4, 4.4, 18.4], [4.5, 18.6, 3.6, 17.4], [3.4, 18.5, 4.2, 17.8], [-0.4, 11.6, 0.2, 30.0], [12.6, 12.4, 30.0, 12.0], [8.6, 18.6, 7.4, 19.3], [7.3, 19.5, 8.6, 18.6]]
	for i in 11: put(i, L[i][0], L[i][1], Vector3(L[i][2], 0, L[i][3]), ["stand", "stand_b", "stand"][i % 3])
## The answer. It was there the whole time.
func _sky_says() -> void:
	Snd.gone.day = 1.0; Snd.gone.wind = 1.0; Snd.still = true; var s := 0.0; var s0: float = Snd.wind; await wait(1.9); an(her).play("hush", 0.35); var v: Vector3 = P.global_position - her.position; her.rotation.y = atan2(v.x, v.z); Snd.ui("shh_all", 0.0); W.env.volumetric_fog_enabled = false; var T := 13.45 if not Game.test else 0.3; var a0: Color = W.cur.top; var h0: Color = W.cur.hor; var le: float = W.sun.light_energy; var ae: float = W.env.ambient_light_energy
	while s < T:
		s += get_process_delta_time(); W.wind_hold = lerpf(s0, 0.0, minf(1.0, s)); var k := smoothstep(1.4, T * 0.9, s); W.env.fog_sky_affect = 0.75 * (1.0 - smoothstep(0.0, 3.0, s)); W.sky.set_shader_parameter("sun_glow", 0.6 * (1.0 - 0.8 * k)); W.sky.set_shader_parameter("stars", 5.0 * k); W.sky.set_shader_parameter("clouds", 0.25 * (1.0 - k)); W.sky.set_shader_parameter("top", a0.lerp(Color(0.012, 0.03, 0.085), k * 0.9)); W.sky.set_shader_parameter("hor", h0.lerp(Color(0.10, 0.15, 0.24), k * 0.9)); W.sun.light_energy = le * lerpf(1.0, 0.42, k); W.env.ambient_light_energy = ae * lerpf(1.0, 0.55, k)
		for i in 13: var q: Dictionary = K.people[i]; if s > 1.7 + 0.42 * i and q.a.assigned_animation != "hush": var w: Vector3 = P.global_position - q.n.position; q.n.rotation.y = atan2(w.x, w.z); q.n.reset_physics_interpolation(); q.a.play("hush", 0.5)
		await get_tree().process_frame
	Game.hud.black.color = Color(0, 0, 0, 1); Game.cine = true; P.freeze = true; W.wind_hold = -1.0; await wait(3.2)
# ---------------------------------------------------------------- SILENCE
var hits := [0, 0]
var busy_ := false
func _silence() -> void:
	stage = "silence"; maul.queue_free(); maul = _maul(); P.cam.add_child(maul); maul.scale = Vector3.ONE * 0.9; for m in maul.get_children(): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rest_ := Transform3D(Basis.from_euler(Vector3(-0.5, 0.25, -0.22)), Vector3(0.33, -0.86, -0.50)); maul.transform = rest_; D.worn = false; D.on = false; goal("Break them both"); hits = [0, 0]; S.checkpoint(func(): P.put(W.on(5.6, 18.2, 0.05), 180.0))
	var b := []; for i in 2: var q: Node3D = W.things.dish[i].n; var x: StaticBody3D = W.box_body(q.global_position + Vector3(0, 1.15, 0), Vector3(1.25, 2.3, 1.25)); x.collision_layer = 6; W.act_on(x, "Break it", _swing.bind(i, rest_)); b.append(x)
	while hits[0] < 3 or hits[1] < 3:
		job_b = b[0] if hits[0] < 3 else b[1]; for i in 2: if hits[i] >= 3 and is_instance_valid(b[i]): b[i].queue_free()
		if hits[0] + hits[1] > 0: _arrive(get_physics_process_delta_time())
		await fr()
	for x in b: if is_instance_valid(x): x.queue_free()
	job_b = null; await wait(1.2); goal("Now the crystal"); var st: Vector3 = W.on(7.3, 17.6); W.prop("tree_stump_01", st - Vector3(0, 0.03, 0), 40.0, {"dead": 1, "s": 0.55}); var g := Sink.crystal(); W.add_child(g); g.position = st + Vector3(0, 0.29, 0); Game.take("crystal"); var done := [false]; var go := func(): while not done[0]: _arrive(get_physics_process_delta_time()); await fr()
	go.call(); await job(st + Vector3(0, 0.35, 0), Vector3(0.6, 0.8, 0.6), "Break it"); await _down(rest_); Snd.at("crystal", st + Vector3(0, 0.3, 0), 5.0, 26.0); P.shake = 0.25; g.queue_free(); done[0] = true; goal(""); await wait(0.9); create_tween().tween_property(maul, "position:y", -2.2, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); await wait(0.9); Snd.at("drop_wood_0", P.global_position, -8.0); maul.queue_free(); await _inspected(); await _house(); await _years(); await _visitor()
func _down(rest_: Transform3D) -> void:
	var t := create_tween(); t.tween_property(maul, "transform", Transform3D(Basis.from_euler(Vector3(0.35, 0.1, -0.05)), Vector3(0.20, -0.30, -0.45)), 0.02 if Game.test else 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT); t.tween_property(maul, "transform", Transform3D(Basis.from_euler(Vector3(-1.75, 0.1, 0.0)), Vector3(0.10, -0.42, -0.35)), 0.02 if Game.test else 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); await t.finished
	create_tween().tween_property(maul, "transform", rest_, 0.5).set_trans(Tween.TRANS_SINE)
func _swing(i: int, rest_: Transform3D) -> void:
	if busy_ or hits[i] >= 3: return
	busy_ = true; await _down(rest_); var q: Dictionary = W.things.dish[i]; var p: Vector3 = q.n.global_position + Vector3(0, 1.6, 0); Snd.at("smash_%d" % hits[i], p, 6.0, 60.0, randf_range(0.95, 1.05)); P.shake = 0.6; hits[i] += 1; var h: Node3D = q.h; var t := create_tween().set_parallel(true)
	match hits[i]:
		1: t.tween_property(h, "rotation_degrees", h.rotation_degrees + Vector3(24, 31, 12), 0.12)
		2: t.tween_property(h, "rotation_degrees", h.rotation_degrees + Vector3(38, -22, 30), 0.14); t.tween_property(h, "position:y", 1.52, 0.14); t.tween_property(h, "scale", Vector3(1.0, 0.94, 0.90), 0.1)
		3: t.tween_property(h, "position", Vector3(0.55 if i else -0.55, 0.24, 0.35), 0.42).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); t.tween_property(h, "rotation_degrees", Vector3(78, 40 * i - 20, 14), 0.42)
	await wait(0.55); busy_ = false
## It comes at a run, and then it stands there with its hand out, and waits for her to finish.
func _arrive(d: float) -> void:
	if not H.visible: H.position = W.on(-11.0, 13.5); H.visible = true; H.heed.active = true; H.st = Hush.OFF; H.reset_physics_interpolation()
	var v: Vector3 = P.global_position - H.position; v.y = 0.0; var l := v.length(); var sp := 4.4 if l > 5.0 else (1.5 if l > 2.1 else 0.0); H.yaw = lerp_angle(H.yaw, atan2(v.x, v.z), 1.0 - exp(-d * 5.0)); H.rotation.y = H.yaw; if sp > 0.0: H.position = W.squeeze(H.position, H.position + v / l * sp * d, 0.3); H.position.y = W.ground(H.position.x, H.position.z)
	H._play("charge" if sp > 3.0 else ("walk_out" if sp > 0.0 else "listen"), 1.1); Snd.hush_goal = 0.5 * smoothstep(9.0, 2.0, l); Snd.fear = smoothstep(12.0, 2.0, l)
## Nothing is making any noise now but her heart. It gets down on its haunches to hear it.
func _inspected() -> void:
	stage = "film"; Game.cine = true; P.freeze = true; var v: Vector3 = H.position - P.global_position; v.y = 0.0; if v.length() < 0.5: v = Vector3(0, 0, -1)
	var g: Vector3 = P.global_position + v.normalized() * 1.25; var y0: float = P.yaw; var y1: float = S.face(P.global_position, g); var t := create_tween(); t.tween_method(func(k): P.yaw = y0 + wrapf(y1 - y0, -180.0, 180.0) * k; P.pitch = lerpf(P.pitch, -4.0, k); P._aim(), 0.0, 1.0, 0.03 if Game.test else 1.3).set_trans(Tween.TRANS_SINE); await move([Vector3(g.x, 0, g.z)], 0.9, "walk_out"); H.yaw = atan2(-v.x, -v.z); H.rotation.y = H.yaw; H.an.play("squat", 1.1); Snd.at("bone_4", H.position + Vector3.UP, 0.0, 12.0, 0.5); Snd.hush_goal = 0.0; Snd.fear = 0.0; Snd.still = true; await wait(1.2)
	for i in 9:
		Snd.ui("beat", lerpf(-2.0, -12.0, i / 8.0), lerpf(1.04, 0.95, i / 8.0), "UI"); if i < 7: P.pitch = lerpf(P.pitch, -12.0, 0.4); P._aim()
		await wait(lerpf(0.52, 1.25, i / 8.0))
	await wait(1.0); H.an.play("idle_out", 1.4); await wait(1.8); await out(1.0, 2.2); H.visible = false; await wait(1.4)
# ---- and then every other sound there is
func _house() -> void:
	stage = "house"; W.set_tod("day"); W.fog_mul = 1.6; W._apply(); for k in W.lamps: W.lamps[k].on = k in ["hall", "kitchen"]; W._lamp(k)
	K.off(); her.visible = false; for k in ["front", "study", "cellar"]: if W.doors[k].is_open: W.doors[k].toggle(true, true, true)
	var KF := 0.18; var G := 0.5; W.things.clock_tick.stream_paused = false; W.toggle_tv(false); var sn := func(nm: String, nd: Node3D, db: float, r: float) -> AudioStreamPlayer3D: return Snd.loop_at(nm, nd, db, r)
	todo = [{"p": Vector3(-2.49, 1.45, -0.44), "s": Vector3(0.75, 2.1, 0.75), "t": "Stop the clock", "l": W.things.clock_tick, "e": "switch"}, {"p": Vector3(3.79, KF + 0.9, -6.15), "s": Vector3(0.95, 1.9, 0.95), "t": "Pull the plug", "l": W.things.fr, "e": "unplug"}, {"p": W.things.sink.position, "s": Vector3(0.85, 0.55, 0.75), "t": "Turn the tap off", "l": sn.call("drip", W.things.sink, 4.0, 8.0), "e": "switch"}, {"p": Vector3(-2.93, G + 0.85, 1.575), "s": Vector3(0.85, 0.75, 0.75), "t": "Turn it off", "l": sn.call("static", W.things.tv, -6.0, 8.0), "e": "unplug"}, {"p": Vector3(0.20, G + 0.88, -0.42), "s": Vector3(0.36, 0.34, 0.36), "t": "Pull the wire out", "l": sn.call("tape", W.things.answer, 4.0, 6.0), "e": "unplug"}]
	for q in todo: var b: StaticBody3D = W.box_body(q.p, q.s); b.collision_layer = 6; q.b = b; W.act_on(b, q.t, _stop.bind(q))
	H.st = Hush.OFF; H.position = Vector3(-0.45, 0.5, -2.2); H.yaw = 0.0; H.visible = true; H.heed.active = true; H.path = []; H._play("idle_in"); H.reset_physics_interpolation(); D.worn = true; D.on = true; P.put(Vector3(-0.9, 0.53, 2.1), -14.0, 2.0); P.freeze = false; Game.cine = false; S.checkpoint(func(): P.put(Vector3(-0.9, 0.53, 2.1), -14.0, 2.0)); await out(0.0, 2.8); goal("Stop everything that makes a noise"); await wait(3.0); if todo.size() == 5: Game.toast.emit("It knows where they are. Watch its head.")
	while todo.size(): job_b = todo[0].b; _with_her(get_physics_process_delta_time()); await fr()
	job_b = null; goal("One more"); var go := [true]; var lead := func(): while go[0]: _with_her(get_physics_process_delta_time()); await fr()
	lead.call(); await job(Vector3(0.262, G + 0.92, -0.95), Vector3(0.40, 0.34, 0.5), "Put the recorder down"); go[0] = false; goal(""); D.worn = false; D.on = false; Snd.ui("switch", -10.0, 0.8, "SFX"); var r: Node3D = W.prop("portable_cassette_player", Vector3(0.235, G + 0.772, -0.80), -80.0, {"dead": 1, "s": 1.2}); var unused := r
	create_tween().tween_property(Game.hud.meter, "modulate:a", 0.0, 1.5); Snd.still = true; Snd.gone.day = 1.0; Snd.gone.wind = 1.0; await wait(1.6); Game.cine = true; P.freeze = true; var me: Vector3 = Vector3(-0.45, 0.53, 0.2); H.position = Vector3(-0.55, 0.5, -2.1); H.yaw = 0.0; H.rotation.y = 0.0; H.reset_physics_interpolation(); H.heed.want = 0.0; H.heed.tilt = 0.0
	create_tween().tween_method(func(x): P.pitch = x, P.pitch, 9.0, 0.03 if Game.test else 2.2); await S._turn(P.yaw + wrapf(S.face(P.global_position, H.position) - P.yaw, -180.0, 180.0), 1.1); H._play("walk_in", 0.6); await move([Vector3(P.global_position.x + (H.position.x - P.global_position.x) * 0.6, 0.5, lerpf(H.position.z, P.global_position.z, 0.35))], 0.5, "walk_in"); H.an.play("shh", 0.5); H.an.speed_scale = 0.9; await wait(3.6); await out(1.0, 1.0); H.visible = false; var unused2 := me; await wait(1.0)
func _stop(q: Dictionary) -> void:
	if not q in todo: return
	todo.erase(q); Snd.at(q.e, q.p, 0.0, 14.0)
	if is_instance_valid(q.l):
		if q.l == W.things.clock_tick or q.l == W.things.fr: q.l.stream_paused = true
		else: q.l.stop()
	q.b.queue_free()
## It goes from one sound to the next with her, and waits by each of them like a dog at a door.
func _with_her(d: float) -> void:
	lead_t -= d; var tgt: Vector3 = P.global_position; if todo.size(): var bd := 1e9; for q in todo: var l: float = (q.p as Vector3).distance_to(P.global_position); if l < bd: bd = l; tgt = q.p
	if lead_t < 0.0: lead_t = 1.2; var a: int = H.g.get_closest_point(H.position); var b: int = H.g.get_closest_point(tgt * Vector3(1, 0, 1) + Vector3(0, 0.5 if tgt.z > -3.6 else 0.18, 0)); H.path = H.g.get_point_path(a, b); if H.path.size() > 1 and H.position.distance_to(H.path[1]) < H.path[0].distance_to(H.path[1]): H.path.remove_at(0)
	var sp := 0.0
	if H.path.size() and Vector2(tgt.x - H.position.x, tgt.z - H.position.z).length() > 1.5 and H.position.distance_to(P.global_position) > 0.95:
		var v: Vector3 = H.path[0] - H.position; var l := Vector2(v.x, v.z).length(); sp = 1.1; if l < 0.14: H.path.remove_at(0)
		else: H.position += v / maxf(l, 0.01) * minf(l, sp * d); H.yaw = lerp_angle(H.yaw, atan2(v.x, v.z), 1.0 - exp(-d * 5.0))
	H.rotation.y = H.yaw; H._play("walk_in" if sp > 0.0 else "idle_in", 0.9); H.heed.want = clampf(wrapf(atan2(tgt.x - H.position.x, tgt.z - H.position.z) - H.yaw, -PI, PI), -1.5, 1.5); Snd.hush_goal = 0.16 * (5 - todo.size()) / 5.0
var young: Node3D
var old: Node3D
func _year(i: int) -> void:
	if young == null: young = F.person("nell", "stand", Vector3.ZERO, 0.9, true); old = F.person("nellold", "stand_b", Vector3.ZERO, 0.9, true)
	W.set_tod(["clear", "dusk", "day", "dawn"][i]); W.fog_mul = [0.3, 0.5, 1.1, 0.8][i]; W._apply(); young.visible = i < 2; old.visible = i >= 2; var who := young if i < 2 else old; var at: Vector3 = [W.on(5.4, 13.7), W.on(5.1, 13.3), W.on(5.5, 13.8), W.on(5.4, 13.9)][i]; var h: Vector3 = [W.on(-1.5, 10.0), W.on(1.6, 11.6), W.on(4.3, 13.0), W.on(6.5, 13.5)][i]
	who.position = at; who.rotation.y = [0.75, 0.55, 0.9, 0.7][i]; F.act(who, ["stand", "stand_b", "stand", "stand_b"][i], 0.0); who.reset_physics_interpolation(); H.visible = true; H.heed.active = false; H.position = h; H.yaw = atan2(at.x - h.x, at.z - h.z) if i < 3 else 0.5; H.rotation.y = H.yaw; H.an.play(["idle_out", "walk_out", "idle_out", "squat"][i], 0.0); H.an.seek(0.4, true); H.an.speed_scale = 0.6 if i != 1 else 0.0; H.reset_physics_interpolation()
## The same corner of the yard as at the beginning.
func _years() -> void:
	stage = "film"; Snd.hush_goal = 0.0; Game.hud.show_game(false); Game.cine = true; W.set_power(false); F.letterbox(); var M: Node = S.get_parent(); M.skip = false; var d: Vector3 = W.things.dish[0].n.global_position; var eye: Vector3 = W.on(d.x + 4.4, d.z + 3.7, 1.15); var to := Vector3(1.6, 2.5, 3.0); var T := F.secs("p05") / 4.0 + 0.35; 
	Snd.say("p05"); Game.hud.black.color.a = 0.0
	for i in 4:
		_year(i)
		await F.shot(eye, eye + Vector3(0.05, 0.02, 0), to, to, T, {"fov": 40.0, "sway": 0.1, "ease": "lin"})
	Game.hud.black.color = Color(0, 0, 0, 1); F.clear_(); H.visible = false; await wait(1.8)
func _beam() -> SpotLight3D:   # the headlights of a car that has stopped
	var l := SpotLight3D.new(); W.add_child(l); l.position = W.on(1.6, 23.0, 0.8); l.look_at(Vector3(-2.7, 1.7, 5.0)); l.light_color = Color(1.0, 0.93, 0.80); l.light_energy = 15.0; l.spot_range = 34.0; l.spot_angle = 21.0; l.spot_attenuation = 0.7; l.light_volumetric_fog_energy = 1.4; l.shadow_enabled = true; l.light_projector = Mats.tex("lens.png"); return l
## Somebody has come down the lane.
func _visitor() -> void:
	W.set_tod("dusk"); W.fog_mul = 1.9; W._apply(); Snd.gone.day = 0.0; W.things.suv.visible = false; Snd.hush = 0.0; var ear := Node3D.new(); W.add_child(ear); ear.position = W.on(1.0, 24.0, 1.0); var car := Snd.loop_at("car", ear, -6.0, 20.0); await wait(3.2); car.stop(); await wait(1.0); Snd.ui("car_door", -6.0, 1.0, "SFX"); await wait(1.2)
	var l := _beam()
	var d: Door = W.doors.front; if d.is_open: d.toggle(true, true, true)
	Game.hud.sub.visible = true; out(0.0, 2.2); Snd.say("k01"); await F.shot(W.on(1.9, 18.6, 1.6), W.on(0.7, 15.6, 1.6), Vector3(-2.4, 2.5, 5.0), Vector3(-2.6, 2.1, 5.0), 4.6 if not Game.test else 0.1, {"fov": 52.0, "sway": 1.4}); Snd.say("k02"); await F.shot(W.on(0.7, 15.6, 1.6), W.on(-0.5, 12.9, 1.6), Vector3(-2.6, 2.1, 5.0), Vector3(-2.7, 1.9, 5.6), 5.2 if not Game.test else 0.1, {"fov": 52.0, "sway": 1.4})
	var who := F.person("nellold", "stand_b", Vector3(-2.75, 0.48, 5.22), atan2(1.9, 7.0), true); who.visible = false; d.toggle(true, false, true); await wait(1.5); who.visible = true; await F.shot(W.on(-0.5, 12.9, 1.6), W.on(-0.7, 12.5, 1.6), Vector3(-2.7, 1.9, 5.6), Vector3(-2.74, 1.8, 5.7), 3.2 if not Game.test else 0.1, {"fov": 46.0, "fov2": 34.0, "sway": 0.9}); Snd.say("k03"); await F.shot(W.on(-0.7, 12.5, 1.6), W.on(-0.75, 12.4, 1.6), Vector3(-2.74, 1.8, 5.7), Vector3(-2.74, 1.85, 5.7), 2.8 if not Game.test else 0.1, {"fov": 34.0, "fov2": 30.0, "sway": 0.6})
	F.act(who, "hush", 0.7); await F.shot(W.on(-0.75, 12.4, 1.6), W.on(-0.75, 12.35, 1.6), Vector3(-2.74, 1.85, 5.7), Vector3(-2.72, 1.95, 5.6), 2.6 if not Game.test else 0.1, {"fov": 30.0, "sway": 0.4})
	H.visible = true; H.heed.active = false; H.position = Vector3(-2.98, 0.06, 4.30); H.yaw = atan2(1.7, 7.9); H.rotation.y = H.yaw; H.an.play("idle_in", 0.0); H.reset_physics_interpolation(); Snd.at("bone_3", H.position, 2.0, 30.0, 0.6); H.an.play("shh", 1.6); H.an.speed_scale = 0.6; await F.shot(W.on(-0.75, 12.35, 1.6), W.on(-0.78, 12.2, 1.6), Vector3(-2.72, 1.95, 5.6), Vector3(-2.62, 2.15, 5.4), 4.2 if not Game.test else 0.1, {"fov": 30.0, "fov2": 24.0, "sway": 0.3}); Game.hud.black.color = Color(0, 0, 0, 1); l.queue_free(); ear.queue_free(); F.clear_(); H.visible = false; await wait(2.4)
# ---------------------------------------------------------------- STAND
func _stand() -> bool:
	stage = "stand"; var at: Vector3 = W.on(GAP.x, GAP.y, 0.05); var y: float = S.face(at, Vector3(-3.0, 0, 0)); P.crouching = false; P.put(at, y, 4.0); P.pos_hold = at; D.worn = false; D.on = false; goal(""); Snd.ui("cloth", -12.0, 0.8, "SFX"); await wait(0.6); Game.toast.emit("Don't move."); var t := 0.0; var said := false
	while t < 10.0:
		t += dt(); var v := Input.get_vector("left", "right", "fwd", "back"); if Game.hud.stick.length() > 0.05: v = Game.hud.stick
		if v.length() > 0.35 and not Game.test: P.pos_hold = Vector3.INF; P.stiff = 0.0; D.worn = true; D.on = true; return false
		P.stiff = 0.75 * smoothstep(3.0, 10.0, t); if t > 3.2 and not said: said = true; Snd.say("r2", her)
		await fr()
	# it comes to see. It straightens her up a little, and then it is satisfied
	Game.hud.show_game(false); var f: Vector3 = W.on(at.x - 0.55, at.z - 1.2); H.position = W.on(9.2, 13.4); H.visible = true; H.heed.active = true; H.heed.want = 0.0; H.st = Hush.OFF; H.reset_physics_interpolation(); Snd.still = true; var fw := func(): await S._turn(P.yaw + wrapf(y - P.yaw, -180.0, 180.0), 5.0)
	fw.call(); await move([Vector3(5.2, 0, 16.4), Vector3(f.x, 0, f.z)], 1.15, "walk_out"); H.yaw = atan2(at.x - H.position.x, at.z - H.position.z); H.rotation.y = H.yaw; Snd.hush_goal = 1.0; H.an.play("listen", 0.6); await wait(4.4); await out(1.0, 1.4); H.visible = false; P.stiff = 0.9; P.zoom = 0.66; await wait(2.2); await _let_go(at, y); await _picture(); return true
## One for one.
func _let_go(at: Vector3, y: float) -> void:
	for i in 13: if i != 11: K.people[i].act = false; K.people[i].n.visible = false
	W.homestead.buzz.visible = false; W.set_power(false); W.set_tod("dawn"); W.fog_mul = 1.0; W._apply(); P.put(at, y, 4.0); Snd.hush_goal = 0.0; Snd.hush = 0.3; Snd.still = false; Snd.wind_max = 0.4; await out(0.0, 3.4); W.set_tod("clear", 7.0 if not Game.test else 0.0); await wait(4.2); Snd.at("gasp_b", her.position + Vector3(0, 1.5, 0), 2.0, 10.0, 1.05); load("res://scripts/crowd.gd").wake(her, "ruth"); await wait(2.4); P.stiff = 0.97
	var pts := [W.on(0.9, 16.2), W.on(-1.2, 12.9), W.on(-2.5, 10.2), Vector3(-2.8, 0.43, 7.0)]; var hum: AudioStreamPlayer3D = null; an(her).play("walk", 0.4); an(her).speed_scale = 0.75
	for i in pts.size():
		var a: Vector3 = her.position; var b: Vector3 = pts[i]; var v := b - a; var l := Vector2(v.x, v.z).length(); var T := l / 0.95; var t := 0.0; var g := Basis(Vector3.UP, atan2(v.x, v.z)).get_rotation_quaternion()
		while t < T:
			t += dt(); var k := clampf(t / T, 0.0, 1.0); her.position = a.lerp(b, k); if i < 3: her.position.y = W.ground(her.position.x, her.position.z)
			her.quaternion = her.quaternion.slerp(g, 0.06); her.reset_physics_interpolation(); await fr()
		if i == 0: hum = Snd.loop_at("hum", her, 6.0, 30.0)
	if hum: hum.stop()
	an(her).play("stand_b", 0.8); var w := at - her.position; await wait(0.9); create_tween().tween_property(her, "rotation:y", her.rotation.y + wrapf(atan2(w.x, w.z) - her.rotation.y, -PI, PI), 1.6); await wait(4.6)   # she looks straight at her
	create_tween().tween_property(her, "rotation:y", her.rotation.y + PI, 1.4); await wait(1.5); her.visible = false; Snd.at("door_close", Vector3(-2.8, 1.5, 5.0), 2.0, 60.0, 0.9); W.set_tod("dusk", 8.0 if not Game.test else 0.0); W.set_power(true); for k in ["hall", "kitchen", "living"]: await wait(1.5); W.lamps[k].on = true; W._lamp(k)
	await wait(1.6); var ho := Node3D.new(); W.add_child(ho); ho.position = Vector3(1.0, 2.0, 5.0); await Snd.say("u12", ho, 12.0); P.stiff = 1.0; await wait(3.0); W.set_tod("night", 6.0 if not Game.test else 0.0); await wait(4.0); W.lamps.nell.on = true; W._lamp("nell"); await wait(4.2); for k in ["kitchen", "living", "hall"]: W.lamps[k].on = false; W._lamp(k); await wait(0.8)
	W.set_tod("dawn", 5.0 if not Game.test else 0.0); await wait(3.4); W.lamps.nell.on = false; W._lamp("nell"); W.set_tod("clear", 6.0 if not Game.test else 0.0); await wait(3.5); var pl := Snd.ui("plane", -7.0, 1.0, "UI"); await wait(8.4); Snd.ui("shutter", 3.0); Game.hud.post.material.set_shader_parameter("bleach", 0.9); Game.hud.black.color = Color(0, 0, 0, 1); if is_instance_valid(pl): create_tween().tween_property(pl, "volume_db", -60.0, 0.5)
	ho.queue_free(); await wait(0.1); Game.hud.post.material.set_shader_parameter("bleach", 0.0)
func _picture() -> void:
	stage = "film"; Game.cine = true; P.freeze = true; P.pos_hold = Vector3.INF; P.zoom = 1.0; var at: Vector3 = W.on(GAP.x, GAP.y); var me := F.person("nell", "stand", at, 0.0); var r: Array = await S.get_parent().snap(at); me.visible = false; var hud: Node = Game.hud; var card := ColorRect.new(); card.color = Color("0a0908"); hud._full(card, hud); hud.move_child(card, 1); var im := TextureRect.new(); im.texture = r[0]; im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; var s: Vector2 = hud.root.size; var h := s.y * 0.86; im.size = Vector2(h * 1.54, h); im.position = (s - im.size) / 2; im.pivot_offset = im.size * r[1]; card.add_child(im)
	Game.hud.sub.visible = true; Snd.gone.day = 0.0; await wait(1.0); await out(0.0, 1.6); await wait(2.2); var tw := create_tween(); tw.tween_property(im, "scale", Vector2.ONE * 7.0, 0.05 if Game.test else 7.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); await tw.finished; await wait(0.6); await Snd.say("u21"); await wait(2.6); Game.hud.black.color = Color(0, 0, 0, 1); card.queue_free(); await wait(2.0)
# ---------------------------------------------------------------- LISTEN
## It has never been hunting anybody.
func _listen() -> void:
	stage = "listen"; goal(""); var v: Vector3 = P.global_position - H.position; v.y = 0.0; if v.length() < 0.3: v = Vector3(-1, 0, 1)
	var at: Vector3 = H.position + v.normalized() * 1.5; at = W.on(at.x, at.z, 0.05); P.put(at, S.face(at, H.position), 14.0); P.pos_hold = at; P.idle = true; P.crouching = false; D.worn = false; D.on = false; Snd.still = true; Snd.hush_goal = 0.0; Game.hud.show_game(true); var ear := Node3D.new(); H.add_child(ear); ear.position = Vector3(0, 2.2, 0.2); Snd.ui("cloth", -10.0, 0.9, "SFX"); var kept := Snd.loop_at("kept", ear, -40.0, 9.0, "UI"); create_tween().tween_property(kept, "volume_db", 3.0, 9.0 if not Game.test else 0.02).set_trans(Tween.TRANS_SINE)
	await wait(10.5); await Snd.say("n710"); await wait(3.2); create_tween().tween_property(kept, "volume_db", -16.0, 0.5); Snd.ui("tread", -17.0, 1.2); H.heed.jerk = 1.0; H.heed.tilt = 0.0; await wait(3.4); await Snd.say("n711"); await wait(1.6)
	Snd.ui("tread", -11.0, 1.1); P.shake = 0.12; create_tween().tween_property(kept, "volume_db", -34.0, 0.6); H.an.play("idle_out", 0.5); Snd.at("bone_4", H.position + Vector3.UP * 2, 2.0, 14.0, 0.5); await wait(2.9); await Snd.say("n712"); await wait(1.3); kept.stop()
	Snd.ui("tread", -6.0, 1.05); P.shake = 0.3; await blink(_look_up); _lid(17.5 if not Game.test else 0.1); await wait(3.6); Snd.ui("tread", -2.0, 1.0); P.shake = 0.5; W.homestead.buzz.visible = false
	# it turns round to her. It can't have known she was there. It does now
	var y0 := H.yaw; var w: Vector3 = P.global_position - H.position; var y1 := y0 + wrapf(atan2(w.x, w.z) - y0, -PI, PI); var t := create_tween(); t.tween_method(func(k): H.yaw = lerpf(y0, y1, k); H.rotation.y = H.yaw, 0.0, 1.0, 0.03 if Game.test else 2.2).set_trans(Tween.TRANS_SINE); create_tween().tween_method(func(x): P.pitch = x, P.pitch, 17.0, 0.03 if Game.test else 1.2); await S._turn(P.yaw + wrapf(S.face(P.global_position, H.position) - P.yaw, -180.0, 180.0), 1.2); H.heed.want = 0.0; await wait(1.4); H.an.play("shh", 0.8); H.an.speed_scale = 0.75; await wait(1.9); Snd.ui("tread", 1.0, 0.95); P.shake = 0.8; await blink(_look_at_you)
	await wait(4.3); Snd.ui("tread", 4.0, 0.88); Snd.ui("boom", 0.0, 0.4); P.shake = 1.0; await wait(0.35); Game.hud.black.color = Color(0, 0, 0, 1); Game.cine = true; P.freeze = true; P.idle = false; P.pos_hold = Vector3.INF; H.visible = false; await wait(5.5); W.sky.set_shader_parameter("lid", 0.0)
func _look_up() -> void:
	for i in 13: K.pose(i, "up")
	an(her).play("up", 0.0)
func _look_at_you() -> void:
	for i in 13: put(i, K.people[i].p.x, K.people[i].p.z, P.global_position, "hush")
	her.rotation.y = atan2(P.global_position.x - her.position.x, P.global_position.z - her.position.z); an(her).play("hush", 0.0)
## Something comes over the sky from one side to the other, and it is a long time coming.
func _lid(T: float) -> void:
	var s := 0.0; var a: float = W.env.ambient_light_energy; var e: float = W.sun.light_energy; var fc: Color = W.env.fog_light_color; W.sky.set_shader_parameter("lid_dir", Vector3(0.55, 0.0, 0.84)); W.env.volumetric_fog_enabled = false; var fd: float = W.env.fog_density; var hd: float = W.env.fog_height_density
	while s < T:
		s += get_process_delta_time(); var k := s / T; W.sky.set_shader_parameter("lid", k); var cl := smoothstep(0.0, 0.22, k); W.env.fog_sky_affect = 0.75 * (1.0 - cl); W.env.fog_density = fd * lerpf(1.0, 0.30, cl); W.env.fog_height_density = hd * lerpf(1.0, 0.3, cl); var q := 1.0 - smoothstep(0.30, 0.95, k); W.env.ambient_light_energy = a * lerpf(0.10, 1.0, q); W.sun.light_energy = e * lerpf(0.05, 1.0, q); W.env.fog_light_color = fc * lerpf(0.05, 1.0, q); if W.fogm: W.fogm.set_shader_parameter("amount", W.cur.ca * W.fog_mul * q)
		await get_tree().process_frame
# ---------------------------------------------------------------- and after that
func _end(e: String) -> void:
	stage = "film"; for l in F.bars: l.queue_free()
	F.bars.clear(); Snd.shut_up(); Game.hud.show_game(false); Game.hud.black.color = Color(0, 0, 0, 1); Game.hud.post.material.set_shader_parameter("drain", 0.22); Game.hud.meter.modulate.a = 1.0; Snd.gone.all = 0.0; Snd.gone.wind = 1.0; Snd.gone.day = 1.0; Game.ended(e); await wait(0.6); await Game.hud.title(ENDS[e], "One of four endings", 3.6, 104); await _credits(e)
const WHO := ["Ruth", "Hunter, orange vest", "Man from the gas company", "Lady who reads the meter", "Hunter's brother, came looking", "Boy with the headphones", "Surveyor", "Surveyor's wife", "Preacher", "Man who sold the photographs", "Deputy", "Walter", "Dale"]
func _credits(e: String) -> void:
	var L := ["[FERMI", "A WhitCo Productions game", "", "[Nell Harlan", "[Walter Harlan", "[Ruth Harlan", "[Dale Krouse", "Voices performed with ZONOS3-Mini and Kokoro,", "from Hugging Face", "", "[Everybody"]; var who := WHO.duplicate(); if e == "stand": who.erase("Ruth"); who.append("Nell")
	for i in who.size(): L.append("%d.  %s" % [i + 1, who[i]])
	L += ["", "Made in Godot", "People built on MakeHuman", "Textures and props from Poly Haven", "Field recordings from Freesound", "Wild turkey scan, Moore Laboratory of Zoology", "Deer skull scan, RISD Nature Lab", "The cat is built on Fripouille, by guillaume.bolis", "Every other model is listed in CREDITS.md", "", "The farm is a real one.", "", "", {"answer": "They heard you.", "silence": "Thank you for being so quiet.", "stand": "There was always somebody in the field.", "listen": "Shh."}[e]]
	var hud: Node = Game.hud; var box := VBoxContainer.new(); box.add_theme_constant_override("separation", 7); hud.add_child(box); box.anchor_left = 0.5; box.anchor_right = 0.5; box.offset_left = -520; box.offset_right = 520
	for q: String in L: var b := Label.new(); var big := q.begins_with("["); b.text = q.trim_prefix("["); b.add_theme_font_override("font", load("res://assets/fonts/%s.ttf" % ("title" if big else "ui"))); b.add_theme_font_size_override("font_size", 40 if big else 23); b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.modulate.a = 0.95 if big else 0.72; b.custom_minimum_size.y = 34.0; box.add_child(b)
	await get_tree().process_frame; var s: Vector2 = hud.root.size; var y := s.y + 20.0; var end := -box.size.y + s.y * 0.5 + 20.0; var hum: AudioStreamPlayer = null; if e in ["stand", "answer"] and not Snd.mute: hum = AudioStreamPlayer.new(); hum.stream = Snd._load("loop/hum", true); hum.bus = "UI"; hum.volume_db = -15.0; add_child(hum); hum.play()
	while y > end: var d := get_process_delta_time(); y -= d * (52.0 if not Game.test else 90000.0) * (7.0 if Input.is_action_pressed("use") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) else 1.0); box.position.y = maxf(y, end); await get_tree().process_frame
	await wait(3.2); if hum: hum.stop()
	box.visible = false; await wait(1.6); if e != "silence": Snd.ui("shh", -6.0)
	await wait(1.8); box.queue_free()
