extends Node
## Photographs the real game from anywhere.  look.tscn -- "tod power light quality lamps,lamps" "x,y,z>x,y,z@fov" ...   A view may start with  do:name=  to set a scene from scenes.gd first.
func _ready() -> void:
	var A := OS.get_cmdline_user_args(); var o := A[0].split(" "); Game.test = true; if not "photos" in o: Game.set_meta("fast", true)
	else: Game.set_meta("nowarm", true)
	RenderingServer.render_loop_enabled = false; var m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var P = m.P; m.hud.black.color.a = 0.0; m.hud.show_game(false); Game.cine = false; P.cam.current = true; P.freeze = true; m.S.dread.stop(); W.woods.light_fire(0.0, true); Game.sets.quality = int(o[3]) if o.size() > 3 else 1; W.quality()
	W.set_tod(o[0]); W.set_power(o[1] == "1"); var ls: PackedStringArray = o[4].split(",") if o.size() > 4 else PackedStringArray(); for k in W.lamps: W.lamps[k].on = k in ls or "all" in ls; W._lamp(k)
	if o[2] == "1": Game.inv.append("flashlight"); P.light_on = true
	if o.size() > 5 and o[5] == "open": for k in W.doors: W.doors[k].lock = ""; W.doors[k].toggle(false, true, true)
	DirAccess.make_dir_recursive_absolute("/tmp/shots"); for i in range(1, A.size()):
		var s := A[i]; if s.begins_with("do:"): var q := s.substr(3).split("="); load("res://tests/scenes.gd").call(q[0], m); s = q[1] if q.size() > 1 else ""
		if s != "":
			var p := s.split(">"); var q := p[1].split("@"); var a := p[0].split_floats(","); var c := q[0].split_floats(","); var at := Vector3(a[0], a[1], a[2]); var to := Vector3(c[0], c[1], c[2])
			if a.size() > 3: at.y += W.ground(at.x, at.z); to.y += W.ground(to.x, to.z) if a[3] > 1.0 else 0.0
			var d := to - at; P.put(at - Vector3(0, 1.6, 0), rad_to_deg(atan2(-d.x, -d.z)), rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))); P.eye = 1.6; Game.sets.fov = float(q[1]) if q.size() > 1 else 72.0; P.cam.fov = Game.sets.fov
		for f in (9 if i > 1 else 36): await get_tree().process_frame   # nothing is drawn here: this machine has no graphics card
		RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await RenderingServer.frame_post_draw; OS.delay_msec(18000 if i == 1 else 7000)   # cloth, leaves and grass have no sun until their shader is ready
		await get_tree().process_frame; await RenderingServer.frame_post_draw; RenderingServer.render_loop_enabled = "costs" in o; get_viewport().get_texture().get_image().save_png("/tmp/shots/lk_%d.png" % i); var vr := get_viewport().get_viewport_rid(); var ri := func(a: int, b: int) -> int: return RenderingServer.viewport_get_render_info(vr, a, b)
		print("LOOK ", i, " t ", Time.get_ticks_msec() / 1000, " seen: draws ", ri.call(0, 2), " tris ", ri.call(0, 1) / 1000, "k   shadows: draws ", ri.call(1, 2), " tris ", ri.call(1, 1) / 1000, "k")
		if "costs" in o:   # which light is paying for what
			var all := [[W.sun, "sun"], [P.lamp, "flashlight"]]; for k in W.lamps: if W.lamps[k].l.visible and W.lamps[k].l.shadow_enabled: all.append([W.lamps[k].l, k])
			all.append([W.homestead.lamp, "cottage"]); all.append([W.woods.fl, "fire"]); W.set_process(false); W.homestead.set_process(false); W.woods.set_process(false); P.set_process(false)
			for q in all:
				if not (q[0].visible and q[0].shadow_enabled): continue
				var d0: int = ri.call(1, 2); var t0: int = ri.call(1, 1); q[0].shadow_enabled = false; for f in 3: await get_tree().process_frame
				print("    ", q[1], ": draws ", d0 - ri.call(1, 2), " tris ", (t0 - ri.call(1, 1)) / 1000, "k"); q[0].shadow_enabled = true; for f in 3: await get_tree().process_frame
			W.set_process(true); W.homestead.set_process(true); W.woods.set_process(true); P.set_process(true)
	print("LOOK memory: textures %d MB, buffers %d MB, all video %d MB, script side %d MB" % [RenderingServer.get_rendering_info(3) / 1048576, RenderingServer.get_rendering_info(4) / 1048576, RenderingServer.get_rendering_info(5) / 1048576, OS.get_static_memory_usage() / 1048576])
	get_tree().quit()
