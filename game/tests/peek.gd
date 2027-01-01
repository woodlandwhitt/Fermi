extends Node3D
## Looks at the built geometry without starting the game. Arguments: day|night, then views as  x,y,z>x,y,z@fov
func _ready() -> void:
	var A := OS.get_cmdline_user_args(); var lay: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/layout.json")); var night: bool = A[0] == "night"
	var g := func(n: String): var q: Node3D = load("res://assets/world/%s.glb" % n).instantiate(); add_child(q); return q
	var put := func(q: Node3D, k: String, up := 0.0): q.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(lay[k].yaw)), Vector3(lay[k].x, lay[k].y + up, lay[k].z))
	var t: Node3D = g.call("terrain"); var tm := ShaderMaterial.new(); tm.shader = load("res://shaders/terrain.gdshader")
	for k in [["grass", "leafy_grass"], ["leaf", "forest_leaves_03"], ["road", "gravel_road"], ["soil", "dry_mud_field_001"], ["mud", "brown_mud_leaves_01"]]: tm.set_shader_parameter(k[0] + "_d", Mats.tex(k[1] + "_d.jpg")); tm.set_shader_parameter(k[0] + "_n", Mats.tex(k[1] + "_n.jpg"))
	for o in t.find_children("*", "MeshInstance3D", true, false): o.set_surface_override_material(0, tm)
	Mats.dress(g.call("house")); var b: Node3D = g.call("barn"); Mats.dress(b); put.call(b, "barn"); var s: Node3D = g.call("shed"); Mats.dress(s); put.call(s, "shed")
	var o2: Node3D = g.call("outbuildings"); Mats.dress(o2); for k in [["Wagon", "wagon"], ["Cottage", "cottage"], ["Smoke", "smoke"], ["Treehouse", "thouse"], ["Shelter", "shelter"], ["Doghouse", "doghouse"]]: for c in o2.find_children(k[0] + "*", "", true, false): if c.get_parent() == o2: put.call(c, k[1], 0.0)
	for c in o2.find_children("Stand*", "", true, false): if c.get_parent() == o2: c.position = Vector3(lay.stand[0], lay.stand[1], lay.stand[2])
	if A[0] == "furn":
		for c in get_children(): c.visible = false
		var x := 0.0; for f in ["furn", "beds"]:
			var q: Node3D = load("res://assets/world/%s.glb" % f).instantiate(); add_child(q); Mats.dress(q); var n := 0
			for c in q.get_children(): if not String(c.name).begins_with("jk") or true: c.position = Vector3((n % 9) * 1.5 - 6.0, 100.0, (n / 9) * 1.6 - 3.0) if f == "furn" else Vector3(n * 2.2 - 2.0, 100.0, 7.0); n += 1
		var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(40, 40); fl.mesh = pm; fl.position.y = 99.99; add_child(fl); fl.material_override = Mats.plain(Color(0.35, 0.33, 0.3)); var ac: Node3D = load("res://assets/props/ArmChair_01.glb").instantiate(); add_child(ac); ac.position = Vector3(6.5, 100, 7); var sb: Node3D = load("res://assets/props/serape.glb").instantiate(); add_child(sb); sb.position = ac.position; var sm := StandardMaterial3D.new(); sm.albedo_texture = Mats.tex("serape_d.jpg"); sm.cull_mode = BaseMaterial3D.CULL_DISABLED; for o in sb.find_children("*", "MeshInstance3D", true, false): o.material_override = sm
		var dl: Node3D = load("res://assets/props/desk_lamp.glb").instantiate(); add_child(dl); dl.position = Vector3(8.0, 100, 7.4)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.5, 0.58, 0.68) if not night else Color(0.02, 0.025, 0.035); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.72, 0.78, 0.88); e.ambient_light_energy = 0.9 if not night else 0.25; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.4; var we := WorldEnvironment.new(); we.environment = e; add_child(we)
	var sun := DirectionalLight3D.new(); sun.light_energy = 1.3 if not night else 0.3; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 90.0; add_child(sun); sun.look_at_from_position(Vector3(-22, 30, 34), Vector3.ZERO)
	var cam := Camera3D.new(); cam.near = 0.05; cam.far = 500; add_child(cam); cam.current = true; var li := OmniLight3D.new(); li.omni_range = 9.0; li.light_energy = 1.6; li.omni_attenuation = 0.8; li.light_specular = 0.2; cam.add_child(li); li.position = Vector3(0.3, 0.3, 0.2); DirAccess.make_dir_recursive_absolute("/tmp/shots")
	for i in range(1, A.size()):
		var p: PackedStringArray = A[i].split(">"); var q: PackedStringArray = p[1].split("@"); var a := p[0].split_floats(","); var c := q[0].split_floats(","); cam.fov = float(q[1]) if q.size() > 1 else 70.0; cam.look_at_from_position(Vector3(a[0], a[1], a[2]), Vector3(c[0], c[1], c[2]), Vector3.UP); li.visible = Vector3(a[0], a[1], a[2]).length() < 400 and a.size() > 3
		for f in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/shots/pk_%d.png" % i); print("PEEK ", i)
	get_tree().quit()
