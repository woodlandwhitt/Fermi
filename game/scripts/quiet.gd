class_name QuietRooms
extends Node3D
## The inside of the cottage. He covered every wall of it in foam, and the floor, and took the bell out of the telephone.
## It is built well above the farm, out of sight, and only when somebody is about to go in.
const O := Vector3(0, 80, 0)
const H := 2.35
var W: Node3D
var chair: Node3D
var bulb: OmniLight3D       # by the front door
var safe: OmniLight3D       # the red one in the darkroom
var down: Node3D            # the door nobody could see from outside, in the passage
var man: Node3D             # who was answering
var prints: Array = []
var box: StaticBody3D
var boxl: OmniLight3D
var foam_m: Material
func at(x: float, y: float, z: float) -> Vector3: return O + Vector3(x, y, z)
static func holds(p: Vector3) -> bool: return p.y > 70.0 and p.y < 120.0 and absf(p.x) < 9.0 and absf(p.z) < 16.0
func build(w: Node3D) -> void:
	W = w; foam_m = Mats.plain(Color(0.105, 0.105, 0.115), 0.97); foam_m.metallic_specular = 0.12
	# x0, z0, x1, z1: where each wall runs. The room is always on the left as you go
	_area([[-2.1, 4.0, 2.1, 4.0, true], [2.1, 4.0, 2.1, 0.0], [2.1, 0.0, 0.65, 0.0], [-0.65, 0.0, -2.1, 0.0], [-2.1, 0.0, -2.1, 4.0]], Rect2(-2.1, 0.0, 4.2, 4.0))
	_area([[0.65, 0.0, 0.65, -6.0], [-0.65, -6.0, -0.65, -3.62], [-0.65, -2.72, -0.65, 0.0]], Rect2(-0.65, -6.0, 1.3, 6.0))
	_area([[2.4, -6.0, 2.4, -10.6], [2.4, -10.6, -2.4, -10.6], [-2.4, -10.6, -2.4, -6.0], [-2.4, -6.0, -0.65, -6.0], [0.65, -6.0, 2.4, -6.0]], Rect2(-2.4, -10.6, 4.8, 4.6))
	var was := W.get_children(); _stairs(); _front(); _dark(); mine = W.get_children().filter(func(q): return not q in was)
## These rooms hang in the air above the farm. Nobody is ever to see them from the ground.
var mine: Array = []
func _process(_dt: float) -> void:
	var c := get_viewport().get_camera_3d(); var v := c != null and holds(c.global_position); if v == visible: return
	visible = v; for q in mine: if is_instance_valid(q) and q is Node3D: q.visible = v
func _exit_tree() -> void: for q in mine: if is_instance_valid(q): q.queue_free()
# ---------------------------------------------------------------- foam
static var _foam: ArrayMesh
func foam() -> ArrayMesh:   # one square of egg crate, a metre across, six points each way
	if _foam: return _foam
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 6; var s := 1.0 / n
	for i in n: for j in n:
		var a := Vector3(-0.5 + i * s, -0.5 + j * s, 0); var q := [a, a + Vector3(s, 0, 0), a + Vector3(s, s, 0), a + Vector3(0, s, 0)]; var t := a + Vector3(s / 2, s / 2, 1.0)
		for k in 4: var u: Vector3 = q[k]; var v: Vector3 = q[(k + 1) % 4]; var nn := (v - u).cross(Vector3(0, 0, 1)).normalized() * 0.55 + Vector3(0, 0, 0.83); for e in [[u, 0.25], [t, 1.0], [v, 0.25]]: st.set_normal(nn.normalized()); st.set_color(Color(e[1], e[1], e[1])); st.add_vertex(e[0])
	_foam = st.commit(); return _foam
func _area(walls: Array, r: Rect2) -> void:
	var L: Array = []; var body := StaticBody3D.new(); add_child(body); var solid := func(c: Vector3, s: Vector3, y := 0.0): var cs := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = s; cs.shape = b; cs.position = c; cs.rotation.y = y; body.add_child(cs)
	for q in walls:
		var a := Vector3(q[0], 0, q[1]); var b := Vector3(q[2], 0, q[3]); var d := b - a; var len_ := d.length(); var ux := d / len_; var nrm := Vector3(ux.z, 0, -ux.x); var mid := (a + b) / 2
		if Vector2(r.get_center().x - mid.x, r.get_center().y - mid.z).dot(Vector2(nrm.x, nrm.z)) < 0.0: nrm = -nrm
		var nu := maxi(1, int(round(len_ / 0.6))); var nv := 4; var x := Vector3.UP.cross(nrm)
		for i in nu: for j in nv:
			var p := a + ux * (len_ * (i + 0.5) / nu) + Vector3(0, H * (j + 0.5) / nv, 0)
			if q.size() > 4 and absf(p.x) < 0.5 and p.y < 2.0: continue   # the door
			L.append(Transform3D(Basis(x * (len_ / nu), Vector3.UP * (H / nv), nrm * 0.055), O + p))
		solid.call(O + mid + Vector3(0, H / 2, 0) - nrm * 0.1, Vector3(len_ + 0.2, H, 0.24), atan2(-ux.z, ux.x)); _plane(O + mid + Vector3(0, H / 2, 0) - nrm * 0.004, Basis(x, Vector3.UP, nrm), Vector2(len_, H), foam_m)
	var nx := maxi(1, int(round(r.size.x / 0.6))); var nz := maxi(1, int(round(r.size.y / 0.6)))
	for i in nx: for j in nz: L.append(Transform3D(Basis(Vector3(r.size.x / nx, 0, 0), Vector3(0, 0, r.size.y / nz), Vector3(0, -0.055, 0)), O + Vector3(r.position.x + r.size.x * (i + 0.5) / nx, H, r.position.y + r.size.y * (j + 0.5) / nz)))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = foam(); mm.instance_count = L.size(); for i in L.size(): mm.set_instance_transform(i, L[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var fm: StandardMaterial3D = foam_m.duplicate(); fm.vertex_color_use_as_albedo = true; fm.albedo_color = Color(0.21, 0.21, 0.225); fm.cull_mode = BaseMaterial3D.CULL_DISABLED; mi.material_override = fm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	var c := O + Vector3(r.get_center().x, 0, r.get_center().y); solid.call(c - Vector3(0, 0.1, 0), Vector3(r.size.x + 0.3, 0.2, r.size.y + 0.02)); solid.call(c + Vector3(0, H + 0.1, 0), Vector3(r.size.x + 0.3, 0.2, r.size.y + 0.3))
	_plane(c, Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), r.size + Vector2(0.14, 0.14), W.fabric("dirty_carpet", Color(0.34, 0.31, 0.29), 1.1)); _plane(c + Vector3(0, H + 0.004, 0), Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), r.size + Vector2(0.14, 0.14), foam_m)
func _plane(p: Vector3, b: Basis, s: Vector2, m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = s; n.mesh = q; n.material_override = m; add_child(n); n.transform = Transform3D(b, p); return n
func _body(p: Vector3, s: Vector3, prompt: String, cb: Callable) -> StaticBody3D: var b: StaticBody3D = W.box_body(p, s); W.act_on(b, prompt, cb); return b
func say(t: String) -> Callable: return func(): Game.toast.emit(t)
# ---------------------------------------------------------------- just inside the door
func _front() -> void:
	var wood: Material = Mats.surface("grey_wood"); W.boxm(Vector3(1.0, 2.04, 0.06), at(0, 1.02, 3.95), wood, self); for x in [-0.55, 0.55]: W.boxm(Vector3(0.10, 2.14, 0.10), at(x, 1.07, 3.94), wood, self)
	W.boxm(Vector3(1.2, 0.10, 0.10), at(0, 2.10, 3.94), wood, self)
	var knob := MeshInstance3D.new(); var ks := SphereMesh.new(); ks.radius = 0.032; ks.height = 0.064; knob.mesh = ks; knob.material_override = Mats.surface("chrome"); add_child(knob); knob.position = at(0.40, 0.98, 3.88)
	# where the paint has gone. Three at a time, all of them from this side, and all of them as high as her own hand
	var dent := SphereMesh.new(); dent.radius = 0.011; dent.height = 0.022; dent.radial_segments = 8; dent.rings = 4; dent.material = Mats.plain(Color(0.035, 0.02, 0.018), 0.9); var D := []; var rng := RandomNumberGenerator.new(); rng.seed = 51
	for i in 74:
		var c := Vector2(rng.randfn(0.0, 0.11), 1.28 + rng.randfn(0.0, 0.10)); for k in 3: D.append(Transform3D(Basis().scaled(Vector3(1.2, 1.0, 0.25)), at(c.x + (k - 1) * 0.034 + rng.randfn(0, 0.004), c.y + rng.randfn(0, 0.006), 3.918)))
	W.multi(dent, D, 9.0)
	_body(at(0, 1.2, 3.88), Vector3(0.95, 1.9, 0.12), "Look at the marks", func(): Game.set_flag("dents"))
	chair = W.prop("painted_wooden_chair_02", at(0.02, 0, 3.02), 0.0, {"prompt": "Chair", "act": say("Pulled up to the door, close enough to knock from. The seat is warm.")})
	W.prop("side_table_01", at(-1.62, 0, 3.35), 90.0, {"dead": 1}); W.prop("phone", at(-1.62, 0.555, 3.35), 90.0, {"prompt": "Telephone", "act": say("He took the bell out and wrapped it in a sock. The sock is next to it, tied shut.")})
	W.prop("tarp_heap", at(1.35, 0, 0.62), 90.0, {"dead": 1}).scale = Vector3(0.55, 1.3, 0.7)
	W.note(at(1.2, 1.42, 3.9), Vector3(0, 180, 2.0), "House rules", "No shoes.\nNo clock.\nDon't swallow if you can help it.\n\nIf anybody knocks, let it answer. It likes to, and it keeps it busy.\n\nIf it knocks and nobody is out there, that's only practice.\n\nW.", "cottage_rules", Vector2(0.19, 0.26), self)
	bulb = OmniLight3D.new(); bulb.light_color = Color(1.0, 0.74, 0.44); bulb.omni_range = 5.0; bulb.light_energy = 3.2; bulb.visible = false; add_child(bulb); bulb.position = at(-1.1, 1.9, 2.5); bulb.shadow_enabled = true
# ---------------------------------------------------------------- the darkroom
const NEG := """shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; uniform sampler2D tex : source_color, filter_linear_mipmap; uniform vec4 rect = vec4(0.0,0.0,1.0,1.0); uniform float lit = 0.15; uniform vec3 back = vec3(1.0,0.16,0.07); uniform float frames = 5.0;
void fragment(){ vec2 f = vec2(UV.x, UV.y*frames); float i = floor(f.y); vec2 u = vec2(f.x, fract(f.y)); float e = step(0.16,u.x)*step(u.x,0.84)*step(0.05,u.y)*step(u.y,0.95); vec2 w = vec2((u.x-0.16)/0.68,(u.y-0.05)/0.90); vec3 c = texture(tex, rect.xy+w*rect.zw+vec2(0.013*i,0.0)).rgb; float g = 1.0-dot(c,vec3(0.3,0.55,0.15));
 float h = step(0.28,abs(fract(UV.y*frames*5.0)-0.5))*step(abs(abs(UV.x-0.5)-0.43),0.032); ALBEDO = back*lit*mix(h*1.0+0.02, g*g*0.9+0.03, e); }"""
func _dark() -> void:
	safe = OmniLight3D.new(); safe.light_color = Color(1.0, 0.07, 0.03); safe.omni_range = 6.5; safe.light_energy = 2.3; safe.omni_attenuation = 0.9; safe.shadow_enabled = true; add_child(safe); safe.position = at(-1.5, 2.02, -9.7); W.boxm(Vector3(0.13, 0.09, 0.13), at(-1.5, 2.12, -9.7), Mats.glow(Color(1.0, 0.06, 0.03), 3.0), self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	W.prop("metal_office_desk", at(0.35, 0, -10.0), 0.0, {"dead": 1}); var iron := Mats.plain(Color(0.50, 0.49, 0.46), 0.5); for i in 2: W.boxm(Vector3(0.34, 0.05, 0.27), at(-0.25 + i * 0.40, 0.82, -10.05), iron, self); W.boxm(Vector3(0.30, 0.01, 0.23), at(-0.25 + i * 0.40, 0.842, -10.05), Mats.plain(Color(0.03, 0.01, 0.01), 0.04), self)
	# lines of film hung up to dry, across the whole room, at the height of your face
	var t: Texture2D = W.ptex[0] if W.ptex.size() else null; var sh := Shader.new(); sh.code = NEG; var uv: Vector2 = W.things.get("first_uv", Vector2(0.7, 0.4)); var rng := RandomNumberGenerator.new(); rng.seed = 8
	for r in 3:
		var z: float = [-7.15, -8.05, -8.95][r]; W.boxm(Vector3(4.7, 0.006, 0.006), at(0, 2.0, z), Mats.plain(Color(0.3, 0.28, 0.25)), self)
		for i in 9:
			var x := -2.05 + i * 0.50 + rng.randf_range(-0.07, 0.07); if absf(x - [0.25, -0.3, 0.3][r]) < 0.34: continue   # a way through
			var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("tex", t); var k := rng.randf_range(0.14, 0.34); var c := uv + Vector2(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.25, 0.25)) * k; m.set_shader_parameter("rect", Vector4(clampf(c.x - k / 2, 0, 1 - k), clampf(c.y - k / 2, 0, 1 - k), k, k)); var q := QuadMesh.new(); var hh := rng.randf_range(0.62, 0.95); q.size = Vector2(0.105, hh); var n := MeshInstance3D.new(); n.mesh = q; n.material_override = m; add_child(n); n.position = at(x, 1.99 - hh / 2, z); n.rotation_degrees.y = rng.randf_range(-35, 35); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			W.boxm(Vector3(0.03, 0.05, 0.02), at(x, 2.0, z), Mats.plain(Color(0.45, 0.33, 0.2)), self)
	# every farm he ever sold a picture to
	for i in 6:
		var side := i / 3; var p := at([-2.3, 2.3][side], 1.48, -6.95 - (i % 3) * 1.15); var b: StaticBody3D = W.box_body(p, Vector3(0.10, 0.44, 0.62)); var im := _farm(i, uv); W.boxm(Vector3(0.014, 0.44, 0.62), p, Mats.plain(Color(0.72, 0.70, 0.64), 0.6), self); var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.56, 0.38); n.mesh = q; var m := StandardMaterial3D.new(); m.albedo_texture = im; m.roughness = 0.35; n.material_override = m; add_child(n); n.position = p + Vector3([0.009, -0.009][side], 0, 0); n.rotation_degrees.y = [90, -90][side]
		W.act_on(b, "Look at the picture", func(): Game.hud.show_photo(im); Game.set_flag("farm_%d" % i)); prints.append(b)
	box = W.box_body(at(0.95, 0.86, -9.98), Vector3(0.52, 0.2, 0.42)); W.boxm(Vector3(0.50, 0.06, 0.40), at(0.95, 0.825, -9.98), iron, self); var lm := ShaderMaterial.new(); lm.shader = sh; lm.set_shader_parameter("tex", t); lm.set_shader_parameter("frames", 1.0); lm.set_shader_parameter("back", Color(1.0, 0.96, 0.88)); lm.set_shader_parameter("lit", 1.1); _plane(at(0.95, 0.857, -9.98), Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector2(0.44, 0.34), lm)
	boxl = OmniLight3D.new(); boxl.light_color = Color(1.0, 0.95, 0.86); boxl.omni_range = 1.7; boxl.light_energy = 0.7; add_child(boxl); boxl.position = at(0.95, 1.05, -9.9)
	W.note(at(-0.95, 1.45, -10.53), Vector3(0, 0, -1.5), "From the pilot's widow", "Mr. Harlan,\n\nYou asked for all of them, so here they are. Forty years of farms.\n\nHe stopped flying after yours. He said he couldn't find a valley with nobody standing in it.\n\nHe said they never looked up.\n\nPlease don't send these back.", "widow", Vector2(0.21, 0.28), self)
func _farm(i: int, uv: Vector2) -> Texture2D:   # other people's land, and the same person in it
	var t: Texture2D = W.ptex[0] if W.ptex.size() else null; if t == null or t.get_width() < 64: return t
	var im: Image = t.get_image(); if im.is_compressed(): im.decompress()
	var s := Vector2(im.get_size()); var k: float = [0.50, 0.36, 0.44, 0.30, 0.56, 0.40][i]; var w := s * k; var o: Vector2 = (uv * s - w * Vector2([0.3, 0.7, 0.22, 0.5, 0.75, 0.35][i], [0.6, 0.35, 0.3, 0.7, 0.55, 0.25][i])).clamp(Vector2.ZERO, s - w); var q := im.get_region(Rect2i(Vector2i(o), Vector2i(w))); q.clear_mipmaps(); if i % 2: q.flip_x()
	q.resize(560, 380, Image.INTERPOLATE_BILINEAR); q.adjust_bcs([0.95, 1.1, 0.8, 1.0, 0.9, 1.05][i], [1.0, 0.85, 1.1, 0.9, 1.2, 0.8][i], [0.5, 0.9, 0.2, 0.0, 0.7, 0.35][i]); q.generate_mipmaps(); return ImageTexture.create_from_image(q)
# ---------------------------------------------------------------- the way down
func _stairs() -> void:
	var wood: Material = Mats.surface("old_wood"); var body := StaticBody3D.new(); add_child(body); var solid := func(c: Vector3, s: Vector3): var cs := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = s; cs.shape = b; cs.position = c; body.add_child(cs)
	for i in 13: var p := at(-0.86 - i * 0.25, -0.17 * (i + 1), -3.17); W.boxm(Vector3(0.28, 0.04, 0.9), p, wood, self); solid.call(p - Vector3(0, 0.18, 0), Vector3(0.28, 0.4, 0.9))
	for z in [-3.64, -2.70]: W.boxm(Vector3(4.2, 5.4, 0.04), at(-2.77, -0.35, z), foam_m, self); solid.call(at(-2.77, -0.35, z + (-0.1 if z < -3.0 else 0.1)), Vector3(4.2, 5.4, 0.2))
	W.boxm(Vector3(4.2, 0.04, 0.95), at(-2.75, 2.35, -3.17), foam_m, self); W.boxm(Vector3(0.04, 5.4, 0.95), at(-4.5, -0.35, -3.17), Mats.plain(Color.BLACK, 1.0), self); solid.call(at(-4.5, -0.35, -3.17), Vector3(0.1, 5.4, 0.95)); solid.call(at(-4.3, -2.4, -3.17), Vector3(0.8, 0.2, 0.95)); W.boxm(Vector3(0.10, 0.3, 0.94), at(-0.70, 2.2, -3.17), foam_m, self)
	down = Node3D.new(); add_child(down); down.position = at(-0.655, 0, -3.62); var leaf := AnimatableBody3D.new(); leaf.sync_to_physics = false; down.add_child(leaf); W.boxm(Vector3(0.045, 2.05, 0.90), Vector3(-0.02, 1.025, 0.45), wood, leaf); var fl := MultiMesh.new(); fl.transform_format = MultiMesh.TRANSFORM_3D; fl.mesh = foam(); fl.instance_count = 8
	for i in 8: fl.set_instance_transform(i, Transform3D(Basis(Vector3(0, 0, -0.45), Vector3(0, 0.51, 0), Vector3(0.05, 0, 0)), Vector3(0.004, 0.256 + 0.512 * (i / 2), 0.225 + 0.45 * (i % 2))))
	var fi := MultiMeshInstance3D.new(); fi.multimesh = fl; var fm: StandardMaterial3D = foam_m.duplicate(); fm.vertex_color_use_as_albedo = true; fm.albedo_color = Color(0.21, 0.21, 0.225); fm.cull_mode = BaseMaterial3D.CULL_DISABLED; fi.material_override = fm; leaf.add_child(fi)
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(0.06, 2.3, 0.90); c.shape = s; c.position = Vector3(-0.02, 1.15, 0.45); leaf.add_child(c); down.set_meta("leaf", leaf)   # foam on the front of it, so that from the passage it is only more wall
func open_down() -> void:
	var l: Node3D = down.get_meta("leaf"); Snd.at("door_open2", down.position + Vector3.UP, 0.0, 14.0, 0.7); create_tween().tween_property(l, "rotation_degrees:y", -104.0, 0.05 if Game.test else 2.6).set_trans(Tween.TRANS_SINE)
## Somebody in the chair, with their back to you.
func sit(v: bool) -> void:
	if man: man.queue_free(); man = null
	if not v: return
	man = load("res://scripts/crowd.gd").make("walt"); add_child(man); man.position = at(0.02, 0, 3.05); man.rotation.y = 0.0
	var a: AnimationPlayer = man.find_children("*", "AnimationPlayer", true, false)[0]; a.play("sit", 0.0); a.advance(0.01); a.stop(true)
	# the pose was made for a table. There isn't one here, so his hands go down on his knees
	var sk: Skeleton3D = man.find_children("*", "Skeleton3D", true, false)[0]
	for e in [".L", ".R"]:
		var k := bone(sk, "lowerleg01" + e); var hip := bone(sk, "upperleg01" + e); if k < 0 or hip < 0: continue
		var knee := sk.get_bone_global_pose(k).origin; hand_to(sk, e, knee.lerp(sk.get_bone_global_pose(hip).origin, 0.22) + Vector3(0, 0.085 / sk.global_basis.get_scale().y, 0))
	man.reset_physics_interpolation()
## Puts one hand somewhere, in the skeleton's own space, and lets the arm work out how.
static func hand_to(sk: Skeleton3D, e: String, to: Vector3) -> void:
	var w := bone(sk, "wrist" + e); if w < 0: return
	for i in 14:
		for b in [bone(sk, "lowerarm01" + e), bone(sk, "upperarm01" + e)]:
			var g := sk.get_bone_global_pose(b); var u := (sk.get_bone_global_pose(w).origin - g.origin).normalized(); var t := (to - g.origin).normalized(); if u.dot(t) > 0.99999: continue
			var q := Quaternion(u, t).slerp(Quaternion.IDENTITY, 0.35); var up := sk.get_bone_global_pose(sk.get_bone_parent(b)).basis.get_rotation_quaternion(); sk.set_bone_pose_rotation(b, up.inverse() * q * g.basis.get_rotation_quaternion())
	sk.set_bone_pose_rotation(w, sk.get_bone_rest(w).basis.get_rotation_quaternion())
static func bone(sk: Skeleton3D, n: String) -> int:
	for i in sk.get_bone_count(): if sk.get_bone_name(i).replace("_", ".") == n: return i
	return -1
