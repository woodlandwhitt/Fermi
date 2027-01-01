extends Node3D
## Draws the shadows that fall on the cottage blind, from real figures, into one sheet: sil.tscn -> assets/tex/blind_people.png
const CW := 176
const CH := 224
func figure(sv: Node, blk: StandardMaterial3D, k: String, pose: String, at: Vector3) -> Node3D:
	var m: Node3D = load("res://scripts/crowd.gd").make(k); sv.add_child(m); m.position = at; var a: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]; a.play(pose, 0.0); a.seek(0.03, true)
	for o in m.find_children("*", "MeshInstance3D", true, false):
		for i in o.mesh.get_surface_count():
			var q: Material = o.get_surface_override_material(i); var h := blk
			if String(o.mesh.surface_get_material(i).resource_name).begins_with("hair"): h = blk.duplicate(); h.albedo_texture = q.get_shader_parameter("tex"); h.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; h.alpha_scissor_threshold = 0.3
			o.set_surface_override_material(i, h)
	return m
func _ready() -> void:
	var sv := SubViewport.new(); sv.size = Vector2i(CW * 4, CH * 4); sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; sv.own_world_3d = true; sv.msaa_3d = Viewport.MSAA_4X; add_child(sv); var c := Camera3D.new(); sv.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 0.88; c.keep_aspect = Camera3D.KEEP_WIDTH; c.current = true; c.position = Vector3(0, 1.36, 3.0)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.WHITE; c.environment = e; var S := Image.create(CW * 3, CH * 4, false, Image.FORMAT_RGB8); var blk := StandardMaterial3D.new(); blk.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; blk.albedo_color = Color.BLACK; blk.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mk := func(k: String, pose: String, x := 0.0, y := 0.0, z := 0.0) -> Node3D: return figure(sv, blk, k, pose, Vector3(x, y, z))
	# each row: who, and three moments
	for r in 4: for f in 3:
		var ms: Array = []
		match r:
			0: var m: Node3D = mk.call("walt", "stand"); var n := Neck.new(m); n.turn(0.0, 0.05, [0.0, 0.34, 0.86][f], [0.0, 0.0, 0.5][f]); ms = [m]
			1: ms = [mk.call("ruth", ["stand", "reach", "press"][f])]
			2: var m: Node3D = mk.call("meter", "stand"); m.rotation.y = PI / 2; var n := Neck.new(m); n.turn(0.0, [0.10, -0.25, -0.55][f], 0.0, [0.0, 0.5, 1.15][f]); ms = [m]
			3: var m: Node3D = mk.call("boy", "stand", -0.10, -0.07); var n := Neck.new(m); n.turn(0.0, 0.1, [0.0, -0.12, -0.25][f]); ms = [m]; if f > 0: var k: Node3D = mk.call("hunter", "stand", [0.0, 0.34, 0.20][f], [0, -0.20, -0.02][f], -0.3); var n2 := Neck.new(k); n2.turn(0.0, 0.1, [0.0, 0.3, 0.55][f]); ms.append(k)
		for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := sv.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(CW, CH, Image.INTERPOLATE_LANCZOS); S.blit_rect(im, Rect2i(0, 0, CW, CH), Vector2i(f * CW, r * CH)); for m in ms: m.queue_free()
		await get_tree().process_frame
	S.save_png("/tmp/shots/sil.png"); print("SIL"); get_tree().quit()
