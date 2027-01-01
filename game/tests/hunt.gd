extends Node
## Turns the Hush loose on a few pretend players in the real house and keeps score.  hunt.tscn -- [hunts]
var m
func f(n: int) -> void: for i in n: await get_tree().physics_frame
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var P = m.P; var H = m.S.hush; var n := int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() else 4; Game.cine = false; P.freeze = true; P.cam.current = true; m.hud.black.color.a = 0.0; Game.chapter = 2; m.S.dread.on = false; Game.flags["god"] = true; W.doors.front.lock = ""; for k in W.doors: if W.doors[k].lock == "": W.doors[k].toggle(false, true, true)
	H.caught.connect(func(): got = true); await f(60); seed(7)
	for who in [["walks about", 5.2, 0.0, false], ["creeps about", 1.7, 0.0, false], ["hides, breathes", 0.55, 0.0, true], ["hides, holds breath", 0.0, 0.0, true], ["same wardrobe every time", 0.55, 0.0, true], ["creeps, stops when it is near", 1.7, 5.0, false], ["walks, stops when it is near", 5.2, 6.0, false]]:
		var T := []; var ms := 0.0; var l0: int = H.leans; var k := 0; var near := 0.0
		for i in n:
			got = false; var t := 0.0; var g := AStar3D.new(); P.hide_n = ""; P.hidden = false; var h: Array = W.hides[(i * 5 + 1) % 13] if who[0] != "same wardrobe every time" else W.hides[4]; var at: Vector3 = Vector3(H.N.values().pick_random()[0], 0.5, 0.0); var ks: Array = H.N.keys().filter(func(q): return H.N[q][1] > -1.0 and H.N[q][1] < 5.0 and not q.ends_with("2") and q != "porch"); var a: Array = H.N[ks.pick_random()]; at = Vector3(a[0], a[1], a[2]); if who[3]: at = h[1] - Vector3(0, 1.6, 0); P.hide_n = h[0]; P.hidden = true; Mind.used(h[0])
			var hold := 0.0; P.put(at, 0.0); H.kills = 0; H.start(Vector3(-2.8, 0.42, 6.3), "house", H.ROAM); Game.make_noise(at + Vector3(0, 0.1, 0), 7.0, "door"); var goal := at; var st := 0.0
			while t < 90.0 and not got:
				await get_tree().physics_frame; var dt := 1.0 / 60.0; t += dt; st -= dt; near = maxf(near, 0.0)
				var dh: Vector3 = H.position - P.global_position; var still: bool = who[2] > 0.0 and absf(dh.y) < 1.6 and Vector2(dh.x, dh.z).length() < who[2]
				if still:   # not a step, and only as much breath as you can hold
					hold += dt; if hold > 9.0: hold = 0.0; Game.make_noise(P.global_position + Vector3(0, 1.6, 0), 1.6, "breath")
				elif not who[3]:   # wander from place to place
					var v: Vector3 = goal - P.global_position; v.y = 0; if v.length() < 0.3: var c: Array = H.N[ks.pick_random()]; goal = H.g.get_point_position(H.g.get_closest_point(P.global_position)); var ph: PackedVector3Array = H.g.get_point_path(H.g.get_closest_point(P.global_position), H.names[ks.pick_random()]); goal = ph[1] if ph.size() > 1 else goal
					var vv: Vector3 = goal - P.global_position; P.global_position += vv.normalized() * minf(vv.length(), (1.15 if who[1] < 2.0 else 2.35) * dt); if st < 0.0: st = 0.5; Game.make_noise(P.global_position, who[1], "step")
				elif st < 0.0: st = 1.15; if who[1] > 0.0: Game.make_noise(P.global_position + Vector3(0, 1.6, 0), who[1], "breath")
			T.append(snapped(t, 1.0)); H.stop()
		print("HUNT ", who[0], ": found ", T.filter(func(x): return x < 90.0).size(), " of ", n, "  seconds ", T, "  put its ear to ", H.leans - l0, " doors")
	print("HUNTED"); get_tree().quit()
var got := false
