extends Node3D
## Grass, weeds and fallen leaves, grown in patches around the camera.
const S := 8.0
const KINDS := ["grass_short", "grass_tall", "weed", "grass_dead"]
var w: Node
var kinds := {}
var patches := {}
var far := 26.0
var dens := 1.0
var queue: Array = []
func setup(world: Node, ms: Dictionary) -> void:
	w = world
	ms["grass_dead"] = ms.grass_short
	for k in KINDS:
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/grass.gdshader"); m.set_shader_parameter("dry", {"grass_short": 0.13, "grass_tall": 0.82, "weed": 0.95, "grass_dead": 1.4}[k]); m.set_shader_parameter("sway", {"grass_short": 0.035, "grass_tall": 0.22, "weed": 0.3, "grass_dead": 0.04}[k])
		if k == "grass_dead": m.set_shader_parameter("dry_c", Color(0.50, 0.42, 0.26)); m.set_shader_parameter("base_c", Color(0.33, 0.27, 0.15))
		if k == "weed": m.set_shader_parameter("dry_c", Color(0.30, 0.22, 0.13)); m.set_shader_parameter("tip_c", Color(0.26, 0.2, 0.12))
		var me: Mesh = ms[k].duplicate(); me.surface_set_material(0, m); kinds[k] = [me, m]
	kinds["leaf"] = [ms.leaf_litter, null]
func set_quality(q: int) -> void:
	far = [11.0, 15.0, 26.0, 38.0][q]; dens = [0.3, 0.5, 1.2, 2.0][q]
	for k in kinds: if kinds[k][1]: kinds[k][1].set_shader_parameter("far", far)
	for p in patches.values(): for n in p: n.queue_free()
	patches.clear(); queue.clear()
func _process(_d: float) -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	var c := cam.global_position; for k in KINDS: kinds[k][1].set_shader_parameter("push", Game.player.global_position if Game.player else Vector3(0, -99, 0))
	if c.y > 26.0 or w.space_at(c) == "cellar": return
	var r := ceili(far / S); var ci := floori(c.x / S); var cj := floori(c.z / S)
	for j in range(-r, r + 1): for i in range(-r, r + 1):
		var id := Vector2i(ci + i, cj + j); if patches.has(id) or id in queue: continue
		if Vector2(c.x - (id.x + 0.5) * S, c.z - (id.y + 0.5) * S).length() < far + S * 0.7: queue.append(id)
	for n in 2:
		if queue.is_empty(): break
		queue.sort_custom(func(a, b): return (Vector2(a) * S).distance_squared_to(Vector2(c.x, c.z)) > (Vector2(b) * S).distance_squared_to(Vector2(c.x, c.z))); _grow(queue.pop_back())
	for id in patches.keys():
		if Vector2(c.x - (id.x + 0.5) * S, c.z - (id.y + 0.5) * S).length() > far + S * 2.2: for n in patches[id]: n.queue_free()
		else: continue
		patches.erase(id)
func _grow(id: Vector2i) -> void:
	var g := RandomNumberGenerator.new(); g.seed = hash(id); var o := Vector3(id.x * S, 0, id.y * S); var L := {"grass_short": PackedFloat32Array(), "grass_tall": PackedFloat32Array(), "weed": PackedFloat32Array(), "grass_dead": PackedFloat32Array(), "leaf": PackedFloat32Array()}; var ctr := o + Vector3(S / 2, 0, S / 2); ctr.y = w.ground(ctr.x, ctr.z)
	for i in int(S * S * 5.5 * dens):
		var x := o.x + g.randf() * S; var z := o.z + g.randf() * S; if w.paved(x, z): continue
		var m: Color = w.mask(x, z); if m.r > 0.35: continue
		var p := Vector3(x, 0.5, z); var sp: String = w.space_at(p); if sp in ["stable", "shed", "barn"]: continue
		var k := "grass_short"; var r := g.randf()
		if z < -16.0 and (absf(w.track(x, z)) < 2.0 or w.foot(x, z) < 0.75 or Vector2(x - 1.7, z + 29.6).length() < 3.3): k = "leaf" if r < 0.22 else ""   # trodden
		elif m.g > 0.5: k = "weed" if r < 0.10 else ("grass_tall" if r < 0.2 else ("leaf" if r < 0.5 else ""))
		elif m.b > 0.5: k = "leaf" if r < 0.55 else ("weed" if r < 0.62 else "")
		elif m.a > 0.45: k = "leaf" if r < 0.05 else "grass_short"
		elif z < -19.0 and z > -38.0 and x > -9.0 and x < 24.0: k = "grass_dead" if r < 0.86 else ("leaf" if r < 0.92 else "")
		else: k = "grass_tall" if r < 0.7 else ("weed" if r < 0.8 else "grass_short")
		if k == "": continue
		var a := g.randf() * TAU; var s := g.randf_range(0.7, 1.3) * (1.5 if k == "grass_dead" else 1.0); var ca := cos(a) * s; var sa := sin(a) * s; L[k].append_array([ca, 0.0, sa, x - ctr.x, 0.0, s, 0.0, w.ground(x, z) - ctr.y, -sa, 0.0, ca, z - ctr.z])
	var out := []
	for k in L:
		if L[k].is_empty(): continue
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = kinds[k][0]; mm.instance_count = L[k].size() / 12; mm.buffer = L[k]; var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); n.position = ctr; out.append(n)
	patches[id] = out
