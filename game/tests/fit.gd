extends Node
## Does anything on the screen sit on anything else? By thumb and by keyboard, on four shapes of screen.   fit.tscn -- [touch|keys] [photo]
var S   # the HUD looks for the story on the running scene, and here that is this
func _ready() -> void:
	var A := OS.get_cmdline_user_args(); var thumb := not "keys" in A; DirAccess.make_dir_recursive_absolute("/tmp/shots")
	Game.test = true; Snd.mute = true; Game.touch = thumb; Game.sets.quality = 0; Game.set_meta("fast", true); Game.sets.think = true; AudioServer.set_bus_mute(0, true); var m = load("res://main.tscn").instantiate(); add_child(m)
	RenderingServer.render_loop_enabled = false   # drawn only for the last few frames: needs --fixed-fps 60
	while m.S == null or m.load_l.visible: await get_tree().process_frame
	S = m.S; var H = m.hud; var P = m.P; P.cam.current = true; H.black.color.a = 0.0; Game.cine = false; for k in ["flashlight", "housekey"]: if not k in Game.inv: Game.inv.append(k)
	m.W.set_power(false); P.put(Vector3(-1.4, 0.45, 0.4), 30.0); H.show_game(true); m.S.goal("Find a way into the cellar.  The key is wherever she kept the time") ; m.S.hush.start(Vector3(4.8, 0.45, -1.0), "house", m.S.hush.ROAM); var bad := 0
	for z in [Vector2i(1158, 540), Vector2i(960, 540), Vector2i(1200, 540), Vector2i(800, 600)]:
		if "photo" in A and z.x != 1158: continue
		get_window().size = z; for i in 20: await get_tree().process_frame
		H._process(0.0); var R := {}; var v: Vector2 = H.root.size; R["thinking map"] = Rect2(H.think_map.spot, MindMap.PLATE).grow(8)
		R["needle"] = H.meter.get_global_transform() * Rect2(Vector2.ZERO, H.meter.size); R["battery"] = Rect2(H.bat.global_position, Vector2(H.bat.get_minimum_size().x if H.bat.autowrap_mode == 0 else 170.0, 24)); R["task"] = Rect2(H.obj.global_position, Vector2(H.obj.size.x, H.obj.get_line_count() * H.obj.get_line_height()))
		R["prompt"] = Rect2(Vector2(v.x * 0.5 - 200, v.y * 0.5 - 10), Vector2(400, 84)); R["speech"] = Rect2(Vector2(v.x * 0.5 - 520, v.y - 110), Vector2(1040, 70)) if not thumb else Rect2()
		if thumb: for k in H.btns: R["button " + k] = Rect2(H.btns[k].p - Vector2.ONE * H.btns[k].r, Vector2.ONE * 2.0 * H.btns[k].r)
		var ks := R.keys(); print("FIT ", "thumb " if thumb else "keys ", z, " screen ", v, "  map at ", H.think_map.spot, "  task lines ", H.obj.get_line_count())
		for i in ks.size():
			if R[ks[i]].has_area() and not Rect2(Vector2.ZERO, v).encloses(R[ks[i]]) : print("FIT    off the screen: ", ks[i], " ", R[ks[i]]); bad += 1
			for j in range(i + 1, ks.size()):
				if R[ks[i]].has_area() and R[ks[j]].has_area() and R[ks[i]].intersects(R[ks[j]]): print("FIT    ", ks[i], " sits on ", ks[j], "  ", R[ks[i]], " ", R[ks[j]]); bad += 1
	if "photo" in A:
		for i in 40:
			await get_tree().process_frame; if i % 15 == 0: print("FIT frame ", i, " ", Time.get_ticks_msec())
		RenderingServer.render_loop_enabled = true; for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/shots/fit_%s.png" % ("touch" if thumb else "keys"))
	print("FIT ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()
