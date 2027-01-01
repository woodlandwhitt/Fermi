extends Node
## Leaves the farm alone for hours of game time, to see whether anything gives way.  idle.tscn -- frames [what]
var m
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); var A := OS.get_cmdline_user_args(); var n := int(A[0]); var k := A[1] if A.size() > 1 else ""; m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	m.P.freeze = k != "walk"; m.P.cam.current = true; Game.cine = false; var H = m.S.hush; if k == "hush": Game.flags["god"] = true; H.start(Vector3(-2.8, 0.42, 6.3), "house", H.ROAM); m.P.put(Vector3(-4.0, 0.5, 0.0), 0.0); m.P.hide_n = "nowhere"; m.P.hidden = true
	if k == "bodies":
		for i in 14: var b := RigidBody3D.new(); var c := CollisionShape3D.new(); var q := BoxShape3D.new(); q.size = Vector3.ONE * 0.2; c.shape = q; b.add_child(c); b.can_sleep = false; m.add_child(b); b.position = Vector3(-4.0 + 0.3 * (i % 7), 1.5 + 0.3 * (i / 7), 2.0)
	if k == "cycle":
		Game.flags["god"] = true; for i in n:
			H.start(Vector3(-2.8, 0.42, 6.3), "house", H.ROAM); m.P.put(Vector3(-2.8, 0.45, 4.0), 0.0)
			for j in 40: await get_tree().physics_frame; if j % 9 == 0: Game.make_noise(m.P.global_position, 8.0, "step")
			H.stop(); if i % 200 == 0: print("IDLE cycle ", i, " kills ", H.kills)
		print("IDLE DONE"); get_tree().quit(); return
	var t0 := Time.get_ticks_msec(); for i in n:
		await get_tree().physics_frame
		if i % 20000 == 0: print("IDLE ", i, "  ", (Time.get_ticks_msec() - t0) / 1000, "s  objects ", Performance.get_monitor(Performance.OBJECT_COUNT), " mem ", snappedf(OS.get_static_memory_usage() / 1048576.0, 0.1), " active bodies ", Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS))
	print("IDLE DONE"); get_tree().quit()
