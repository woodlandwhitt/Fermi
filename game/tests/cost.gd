extends Node
## Adds up what a view costs, by kind of thing, without drawing it: godot --headless res://tests/cost.tscn -- quality
func _ready() -> void:
	Game.test = true; Snd.mute = true; var m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var P = m.P; var a := OS.get_cmdline_user_args(); Game.sets.quality = int(a[0]) if a.size() else 1; W.quality(); P.cam.current = true; P.freeze = true; var wd = W.woods
	for v in [["fire, looking at the house", W.on(-1.9, -36.4, 0.05), Vector3(1.2, 0, -30.5), "dawn"], ["track", wd.along(32.5), wd.along(20.0), "dawn"], ["lane, looking at the barn", W.on(-25.0, 20.6), W.barn(Vector3(0, 0, 0)), "dusk"], ["front of the house", W.on(-3.0, 19.0), Vector3(0, 0, 0), "dusk"], ["field", W.at(13.5, 29.5), W.at(-12, 60), "deep"]]:
		W.set_tod(v[3]); P.put(v[1] + Vector3(0, 0.05, 0), m.S.face(v[1], v[2])); for i in 90: await get_tree().process_frame
		var c: Camera3D = P.cam; var fr := c.get_frustum(); var T := {}; var D := {}; var tt := 0; var td := 0
		for n in W.find_children("*", "GeometryInstance3D", true, false):
			if not n.is_visible_in_tree() or n is Label3D or n is CPUParticles3D: continue
			var bb: AABB = n.global_transform * n.get_aabb(); var ctr := bb.get_center(); var d := ctr.distance_to(c.global_position)
			if n.visibility_range_end > 0.0 and d > n.visibility_range_end or n.visibility_range_begin > 0.0 and d < n.visibility_range_begin or n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY: continue
			var out := false
			for pl in fr: if pl.distance_to(bb.get_support(-pl.normal)) > 0.0: out = true; break
			if out: continue
			var me: Mesh = n.multimesh.mesh if n is MultiMeshInstance3D and n.multimesh else (n.mesh if n is MeshInstance3D else null); if me == null: continue
			var k := 1; if n is MultiMeshInstance3D: k = n.multimesh.visible_instance_count if n.multimesh.visible_instance_count >= 0 else n.multimesh.instance_count
			var t := 0; for s in me.get_surface_count(): t += (me.surface_get_array_index_len(s) if me is ArrayMesh and me.surface_get_array_index_len(s) > 0 else (me.surface_get_array_len(s) if me is ArrayMesh else 24)) / 3
			var nm: String = me.resource_name if me.resource_name != "" else me.get_class(); T[nm] = T.get(nm, 0) + t * k; D[nm] = D.get(nm, 0) + me.get_surface_count(); tt += t * k; td += me.get_surface_count()
		var ks := T.keys(); ks.sort_custom(func(x, y): return T[x] > T[y]); var s := ""; for k in ks.slice(0, 13): s += "%s %dk/%d  " % [k, T[k] / 1000, D[k]]
		var kd := D.keys(); kd.sort_custom(func(x, y): return D[x] > D[y]); var s2 := ""; for k in kd.slice(0, 8): s2 += "%s %d  " % [k, D[k]]
		print(v[0], ": ", tt / 1000, "k tris, ", td, " draws\n   most tris: ", s, "\n   most draws: ", s2)
	get_tree().quit()
