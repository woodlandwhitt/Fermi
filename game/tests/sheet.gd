extends Node
func _ready() -> void:
	Game.test = false; Game.set_meta("fast", true); AudioServer.set_bus_mute(0, true); Game.sets.quality = 1; RenderingServer.render_loop_enabled = false; var m = load("res://main.tscn").instantiate(); m.again = "menu"; add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	while m.menu == null: await get_tree().process_frame
	await m._leave_menu(); var W = m.W; var f := Film.new(m); m.add_child(f); Game.cine = true; m.hud.black.color.a = 0.0; W.set_tod("clear"); W.set_power(false); W._apply(); W.quality_photo(true)
	W.sun.look_at_from_position(Vector3(-0.36, 0.42, 0.84) * 50.0, Vector3.ZERO); W.sun.light_energy = 2.6; W.env.ambient_light_energy *= 0.6
	for o in W.get_node("house").find_children("*", "GeometryInstance3D", true, false): o.visible = o.visible and o.cast_shadow != 3; o.cast_shadow = 0
	var l = W.sheets[1]; var mid: Vector3 = l.global_position; f.cam.current = true; f.cam.fov = 50; f.cam.look_at_from_position(mid + Vector3(-0.6, 0.0, -4.6), mid)
	var b := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = 0.25; sp.height = 0.5; b.mesh = sp; W.add_child(b); b.position = mid + Vector3(0, 0.3, 0.6)
	var sm := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(0.8, 0.8); q.orientation = PlaneMesh.FACE_Z; sm.mesh = q; var s := StandardMaterial3D.new(); s.cull_mode = BaseMaterial3D.CULL_DISABLED; s.backlight_enabled = true; s.backlight = Color(0.6, 0.6, 0.6); sm.material_override = s; sm.cast_shadow = 0; W.add_child(sm); sm.position = mid + Vector3(1.1, 0.6, -0.5)
	var all: Array = []; for o in m.find_children("*", "GeometryInstance3D", true, false): if o.is_visible_in_tree() and o != sm and not o in W.sheets: all.append(o)
	var lit := func() -> Color:
		RenderingServer.render_loop_enabled = true; for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im: Image = get_viewport().get_texture().get_image(); RenderingServer.render_loop_enabled = false; var q_: Vector2 = f.cam.unproject_position(sm.position) * Vector2(im.get_size()) / get_viewport().get_visible_rect().size; return im.get_pixel(int(q_.x), int(q_.y))
	for o in all: o.visible = false
	m.hud.visible = false; W.env.ambient_light_energy = 0.0; W.env.fog_enabled = false
	print("SHEET all hidden: ", await lit.call(), " of ", all.size()); var todo: Array = [all]; var n := 0
	while todo.size() and n < 60:
		var g: Array = todo.pop_back(); n += 1; for o in g: o.visible = true
		var c: Color = await lit.call(); if c.r < 0.3: c = await lit.call()
		for o in g: o.visible = false
		if c.r > 0.3: continue
		if g.size() == 1: print("SHEET THIS ONE: ", g[0].get_path(), " cast ", g[0].cast_shadow, " box ", g[0].global_transform * g[0].get_aabb(), " ", g[0].get_class()); continue
		todo.append(g.slice(0, g.size() / 2)); todo.append(g.slice(g.size() / 2))
	print("SHEET steps ", n); get_tree().quit()
