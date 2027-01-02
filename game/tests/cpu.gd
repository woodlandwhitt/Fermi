extends Node
## Where the frame's time goes on the processor: walks the yard and the house and times every frame, worst first.   cpu.tscn -- [quality]
func _ready() -> void:
	Game.test = false; Snd.mute = true; Game.set_meta("fast", true); Game.sets.quality = int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() else 2; AudioServer.set_bus_mute(0, true); var m = load("res://main.tscn").instantiate(); m.again = "menu"; add_child(m)
	while m.S == null or m.load_l.visible: await get_tree().process_frame
	await m.to_menu(); await get_tree().create_timer(1.0).timeout; m.start(3); while Game.chapter != 3 or Game.cine: await get_tree().process_frame
	var nc := 0; var P = m.P; var W = m.W; Game.flags["god"] = true
	for leg in [["yard", W.on(-14.0, 22.0), W.on(14.0, 4.0), 20.0], ["field", W.at(-20, 30), W.at(-10, 60), 14.0], ["woods", W.on(-20, -30), W.on(20, -36), 14.0], ["house", Vector3(-2.8, 0.5, 3.5), Vector3(-0.5, 0.5, -2.9), 8.0]]:
		var T := PackedFloat32Array(); var t := 0.0; var last := Time.get_ticks_usec(); P.freeze = true
		for i in 90: await get_tree().process_frame
		while t < leg[3]:
			t += 1.0 / 60.0; var p: Vector3 = (leg[1] as Vector3).lerp(leg[2], t / leg[3]); if leg[0] != "house": p.y = W.ground(p.x, p.z) + 0.05
			P.put(p, 90.0 + 40.0 * sin(t)); var a := Time.get_ticks_usec(); await get_tree().process_frame; var ms := float(Time.get_ticks_usec() - a) / 1000.0; T.append(ms); if ms > 2.4: print("SLOW ", leg[0], " ", snappedf(ms, 0.1), " process ", snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.1), " physics ", snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.1), " nodes ", get_tree().get_node_count() - nc, " t ", snappedf(t, 0.1)); nc = get_tree().get_node_count()
			nc = get_tree().get_node_count()
		T.sort(); var n := T.size(); print("CPU %-6s middle %.1f ms   95th %.1f   99th %.1f   worst %.1f" % [leg[0], T[n / 2], T[int(n * 0.95)], T[int(n * 0.99)], T[n - 1]])
	get_tree().quit()
