extends Node3D
## Lines people up in chosen poses: pose.tscn -- cam="x,y,z>x,y,z@fov" ruth:lie:1 farmer:crawl:0.5:90 ...   (name:animation:seconds:yaw)
func _ready() -> void:
	var A := OS.get_cmdline_user_args(); var x := 0.0; var cam := Camera3D.new(); add_child(cam); cam.fov = 50; cam.position = Vector3(1.5, 1.5, 4.0); cam.current = true
	for a in A:
		if a.begins_with("cam="): var p := a.substr(4).split(">"); var q := p[1].split("@"); var f := p[0].split_floats(","); var t := q[0].split_floats(","); cam.fov = float(q[1]) if q.size() > 1 else 50.0; cam.look_at_from_position(Vector3(f[0], f[1], f[2]), Vector3(t[0], t[1], t[2])); continue
		if a == "nofloor": set_meta("nofloor", true); continue
		var s := a.split(":"); var m: Node3D = load("res://scripts/herd.gd").make() if s[0] == "upright" else _it() if s[0] == "it" else load("res://scripts/crowd.gd").make(s[0]); add_child(m); m.position.x = x; x += 1.5; var an: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]; an.play(s[1], 0.0); an.seek(float(s[2]) if s.size() > 2 else 0.5, true); an.pause(); m.rotation_degrees.y = float(s[3]) if s.size() > 3 else 0.0; print(s[0], an.get_animation_list())
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(30, 30); fl.mesh = pm; add_child(fl); fl.visible = not has_meta("nofloor"); fl.material_override = Mats.plain(Color(0.35, 0.33, 0.3)); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.3, 0.33, 0.36); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.7, 0.75, 0.85); e.ambient_light_energy = 0.9; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.5; var we := WorldEnvironment.new(); we.environment = e; add_child(we)
	var sun := DirectionalLight3D.new(); sun.shadow_enabled = true; sun.light_energy = 1.4; add_child(sun); sun.look_at_from_position(Vector3(3, 6, 5), Vector3.ZERO); for f in 8: await get_tree().process_frame
	await RenderingServer.frame_post_draw; DirAccess.make_dir_recursive_absolute("/tmp/shots"); get_viewport().get_texture().get_image().save_png("/tmp/shots/pose.png"); print("POSE"); get_tree().quit()
func _it() -> Node3D:
	var m: Node3D = load("res://assets/creatures/hush.glb").instantiate(); var mt := Mats.creature("hush_d.jpg", "hush_n.jpg", Color(0.60, 0.60, 0.62), 0.36, 0.75, 0.0, 9.0); for o in m.find_children("*", "MeshInstance3D", true, false): o.material_override = mt
	return m
