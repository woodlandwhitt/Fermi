extends Node
## Checks that the field people's network gives the same answers in the game as it did in training, then walks a pretend player across the real
## field past the real crowd, a few dozen times, and counts.  packtest.tscn -- [walks]
var m: Node
var got := false
func frames(n: int) -> void: for i in n: await get_tree().physics_frame
func _ready() -> void:
	Pack.wake(); var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/pack_test.json")); var worst := 0.0
	for i in q.x.size(): var o := Pack.run(PackedFloat32Array(q.x[i])); for k in 3: worst = maxf(worst, absf(o[k] - q.o[i][k]))
	print("PACK same answers, worst difference %.6f" % worst); var t0 := Time.get_ticks_usec(); var x := PackedFloat32Array(q.x[0]); for i in 200: Pack.run(x)
	print("PACK one thought takes %.0f microseconds" % ((Time.get_ticks_usec() - t0) / 200.0))
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var P = m.P; var S = m.S; var C = S.crowd; var n := int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() else 24; Game.cine = false; Game.busy = false; Game.chapter = 3; Game.flags["god"] = true; S.dread.on = false; S.state(3); W.set_tod("deep"); P.cam.current = true; P.freeze = true; C.setup(); C.visible = true; C.caught.connect(func(): got = true); Game.give("flashlight"); seed(11)
	# who walks: hurrying straight across, or somebody who listens and keeps turning the light on whatever is nearest.
	# Every walk is a different one: another gap in the corn, another pace, other habits, and the people are faster or slower. Otherwise thirty walks are one walk.
	var cfgs := [[false, 1.05, 13], [true, 1.2, 3]]
	if OS.get_cmdline_user_args().size() > 1: cfgs = [[true, float(OS.get_cmdline_user_args()[1]), int(OS.get_cmdline_user_args()[2])]]
	if OS.get_cmdline_user_args().size() > 3: C.nerve = float(OS.get_cmdline_user_args()[3])
	for who in ["hurries", "keeps watch"]: for cfg in cfgs:
		var brain: bool = cfg[0]; var c0 := 0; var tt := 0.0; var all := 0.0; seed(11)
		for i in n:
			got = false; S._place_field(); C.mode = "turned"; C.min_d = 0.8; C.speed = cfg[1]; C.tokens = cfg[2]; C.pack = Pack.new() if brain else Straight.new(); for z in C.people: z.s = randf_range(0.8, 1.25); z.since = 3.0; if z.act: z.p = W.on(z.p.x + randf_range(-1.5, 1.5), z.p.z + randf_range(-1.5, 1.5))
			var a: Vector3 = W.at(18.9, 36.0, 0.05); a = W.on(a.x + randf_range(-3.5, 3.5), a.z + randf_range(-3.5, 3.5), 0.05); var b: Vector3 = W.barn(Vector3(-0.3, 0.1, 12.0)); b = W.on(b.x + randf_range(-3.0, 3.0), b.z + randf_range(-3.0, 3.0), 0.05); P.put(a, 0.0); P.light_on = true; P.charge = 1.0; C.pack.last = a
			var pace := randf_range(1.8, 2.4); var every := randf_range(0.8, 2.2); var stay := randf_range(0.35, 0.8); var far := randf_range(2.6, 5.0); var off := 0.0; var hold := 0.0; var hd := atan2(b.x - a.x, b.z - a.z); var yaw := hd; var t := 0.0; var chk := randf_range(0.1, 0.5); var near := 99.0; var act := randf() * every
			while t < 75.0 and not got and P.global_position.distance_to(b) > 2.0:
				await get_tree().physics_frame; var dt := 1.0 / 60.0; t += dt; hold -= dt; act -= dt; var to: Vector3 = b - P.global_position; hd = atan2(to.x, to.z)
				if who == "hurries":
					if hold <= 0.0: off = 0.0; if randf() < chk * dt: off = (1.0 if randf() < 0.5 else -1.0) * randf_range(1.5, 3.0); hold = randf_range(0.5, 1.6)
				elif act < 0.0:   # a glance at whoever is nearest behind, standing still, and then on
					act = every * randf_range(0.7, 1.3); var best := far; off = 0.0
					for z in C.people: if z.act and not C.lit(z.p): var d := Vector2(z.p.x - P.global_position.x, z.p.z - P.global_position.z).length(); if d < best: best = d; off = wrapf(atan2(z.p.x - P.global_position.x, z.p.z - P.global_position.z) - hd, -PI, PI); hold = stay
				elif hold <= 0.0: off = 0.0
				yaw += clampf(wrapf(hd + off - yaw, -PI, PI), -4.5 * dt, 4.5 * dt); var v := Vector3(sin(hd), 0, cos(hd)) * pace * ((0.0 if who != "hurries" else 0.75) if hold > 0.0 else 1.0)
				for z in C.people: if z.act: var e := Vector3(P.global_position.x - z.p.x, 0, P.global_position.z - z.p.z); var d := e.length(); near = minf(near, d); if d < 2.6 and C.lit(z.p): v += e / maxf(d, 0.1) * (2.6 - d) * 1.6   # steps round the ones in front
				var np: Vector3 = P.global_position + v.limit_length(pace + 0.2) * dt; P.global_position = W.on(np.x, np.z, 0.05); P.yaw = rad_to_deg(yaw) + 180.0; P.pitch = 0.0; P._aim()
			c0 += int(got); tt += t; all += near
		var f := float(c0) / n; print("PACK %s. %s, speed %.2f, %d at a time: caught %d of %d (%d%%, give or take %d), nearest on average %.1f m, %.0f s a walk" % [who, "trained" if brain else "straight at you", cfg[1], cfg[2], c0, n, roundi(100.0 * f), roundi(196.0 * sqrt(f * (1.0 - f) / n)), all / n, tt / n])
	print("PACKED"); get_tree().quit()
class Straight extends Pack:
	func step(at: PackedVector3Array, i: int, you: Vector3, _since: float, _mine: float, _deer: bool) -> Vector3: var d := you - at[i]; d.y = 0.0; return d.normalized()
