extends Node
## Renders a set of views: godot res://tests/shots.tscn -- name,name
var out := "/tmp/shots/"
func _ready() -> void:
	Game.test = true; DirAccess.make_dir_recursive_absolute(out); var m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var P = m.P; var want := OS.get_cmdline_user_args(); var V: Dictionary = load("res://tests/views.gd").V
	m.hud.black.color.a = 0.0; m.hud.show_game(false); Game.cine = false; P.cam.current = true; P.freeze = true
	if want.size() > 1: Game.sets.quality = int(want[1]); W.quality()
	for k in V:
		m.S.hush.visible = false; m.S.crowd.off(); m.S.rafter.visible = false; m.S.flock.off(); m.S.upright.visible = false; m.S.herd.clear(); m.S.coat.stop(); m.S.dread.stop(); W.woods.light_fire(0.0, true)
		if want.size() and not k in want[0].split(","): continue
		var v: Dictionary = V[k]; W.fog_mul = v.get("fog", 1.0); W.set_tod(v.get("tod", "night")); W.set_power(v.get("power", false)); for l in W.lamps: W.lamps[l].on = l in v.get("lamps", []); W._lamp(l)
		if v.has("do"): v.do.call(m)
		var p: Vector3 = v.p; var yy: float = v.y
		if v.get("g", false): p.y += W.ground(p.x, p.z)
		if v.get("barn", false): p = W.barn(p); yy += W.lay.barn.yaw
		if v.get("shed", false): p = W.shed(p); yy += W.lay.shed.yaw
		P.put(p - Vector3(0, 1.6, 0), yy, v.get("x", 0.0)); P.light_on = v.get("light", false); P.cam.fov = v.get("fov", 74.0); if v.get("light", false) and not Game.has("flashlight"): Game.inv.append("flashlight")
		if v.has("fn"): load("res://tests/scenes.gd").call(v.fn, m)
		m.hud.show_game(v.get("hud", false)); Snd.hush = v.get("hush", 0.0); Snd.hush_goal = Snd.hush
		for i in mini(v.get("n", 14), int(want[2]) if want.size() > 2 else 999): await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + k + ".png"); print("SHOT ", k, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " texMB ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576, " vMB ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576)
	if want.size() and "ui" in want[0].split(","):
		await grab("title", func(): m.to_menu(); await get_tree().create_timer(6.0).timeout, 3)
		m.menu.queue_free(); m.menu_cam = false; m.S.crowd.off(); W.set_tod("night"); P.cam.current = true; Game.cine = false; m.hud.show_game(true); P.put(Vector3(-0.55, 0.5, 2.4), 0.0); P.light_on = true; Game.batteries = 3; for q in ["tape1", "hat", "crank", "clock"]: Game.inv.append(q)
		Game.objective.emit("Find a way into the cellar"); Game.subtitle.emit("Dad", "When the wind drops, you stop. Wherever you are. You stop, and you hold your breath.", 60.0); m.S.hush.start(Vector3(-0.6, 0.5, -1.2), "house", 3); Snd.hush = 0.45; Snd.hush_goal = 0.45; await grab("hud", func(): m.S.hush.set_physics_process(false); m.S.hush.yaw = 0; m.S.hush.rotation.y = 0; m.S.hush.an.play("walk_in"); m.S.hush.an.seek(0.5, true); await get_tree().create_timer(1.5).timeout, 8)
		await grab("bag", func(): m.hud.bag(), 20); m.hud.close_all(); await grab("note", func(): W.things.photo.get_meta("act").call(), 10); m.hud.close_all()
		Snd.hush = 0.0; P.pitch = 4.0; P._aim(); await grab("kill_hush", func(): Game.cine = true; m.S.hush.pounce(P.cam); m.S.hush.an.seek(0.55, true); m.S.hush.an.speed_scale = 0.0, 24)
		m.S.hush.visible = false; P.put(W.at(12, 45), 70, 3); m.S.crowd.setup(); m.S.crowd.visible = true; W.set_tod("deep"); await grab("kill_crowd", func(): m.S.crowd.grab(P.cam), 10)
	if want.size() and "film" in want[0].split(","):
		m.cam.current = true; m.hud.show_game(false); m.hud.black.color.a = 0; m.S.crowd.off(); W.set_tod("clear"); W.quality_photo(true); m.hud.post.material.set_shader_parameter("drain", 0.0); P.light_on = false; await grab("plane", func(): m.cam.fov = 21; m.cam.look_at_from_position(m.PLOOK + Vector3(sin(-0.3) * 250, 100, cos(-0.3) * 250), m.PLOOK); m.cam.rotation.z -= 0.1, 14); W.quality_photo(false)
		Game.test = false; m._lane(); await get_tree().create_timer(16.0).timeout; m.hud.black.color.a = 0; await grab("lane", func(): pass, 3)
	for i in W.ptex.size(): W.ptex[i].get_image().save_png(out + "photo%d.png" % i)
	get_tree().quit()

func grab(n: String, setup: Callable, frames: int) -> void:
	await setup.call()
	for i in frames: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + n + ".png"); print("SHOT ", n, " static ", OS.get_static_memory_usage() / 1048576, " video ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, " t ", Time.get_ticks_msec() / 1000)
