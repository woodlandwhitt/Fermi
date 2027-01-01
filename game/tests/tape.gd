extends Node
## Two halves. "make": a real hunt in the real house, and keeps what the hunter remembers of it. "show": draws that, without loading the farm.
func _ready() -> void:
	var A := OS.get_cmdline_user_args()
	if A[0] == "make":
		Game.test = true; Snd.mute = true; Game.set_meta("fast", true); var m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
		var P = m.P; var H = m.S.hush; var W = m.W; Game.cine = false; P.freeze = true; Game.flags["god"] = true; m.S.dread.on = false; Game.chapter = 2; W.set_power(true); for k in W.doors: if W.doors[k].lock == "": W.doors[k].toggle(false, true, true)
		await get_tree().create_timer(1.0).timeout; seed(int(A[1])); var ks := ["halB", "den3", "den2", "den", "gatD", "halD", "foot", "fro", "fro2", "bed2", "stu2"]; var i := 0; P.put(Vector3(H.N.halB[0], 0.5, H.N.halB[2]), 0.0); H.start(Vector3(-2.8, 0.42, 6.3), "house", H.ROAM); var t := 0.0; var st := 0.0
		while t < 70.0 and H.st != H.KILL:
			await get_tree().physics_frame; var dt := 1.0 / 60.0; t += dt; st -= dt; var g := Vector3(H.N[ks[i % ks.size()]][0], 0.5, H.N[ks[i % ks.size()]][2]); var v: Vector3 = g - P.global_position; v.y = 0.0
			if v.length() < 0.2: i += 1
			else: P.global_position += v.normalized() * 1.15 * dt
			if st < 0.0: st = 0.85; Game.make_noise(P.global_position, 3.4 if i < 6 else 5.0, "step")
			if absf(t - 9.0) < 0.009: Game.make_noise(Vector3(-4.6, 0.5, -2.0), 16.0, "drop")
		var f := FileAccess.open("/tmp/tape.bin", FileAccess.WRITE); f.store_var(H.tape); print("TAPE ", t, "s state ", H.st, "  heard ", H.ears.size(), "  ", H.tape.get("last", "")); get_tree().quit(); return
	var k: Dictionary = FileAccess.open("/tmp/tape.bin", FileAccess.READ).get_var(); var mm := MindMap.new(); var c := Control.new(); c.size = Vector2(1600, 720); add_child(c); c.add_child(mm); mm.K = k; mm.lv = MindMap.level(k.you.y); mm.t1 = k.end; mm.t0 = maxf(k.start, k.end - 26.0)
	for i in 3: mm.at = lerpf(mm.t0, mm.t1, [0.35, 0.7, 1.0][i]); mm.note = k.last if i == 2 else ""; mm.queue_redraw(); await get_tree().process_frame; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/shots/tape_%d.png" % i)
	print("SHOWN"); get_tree().quit()
