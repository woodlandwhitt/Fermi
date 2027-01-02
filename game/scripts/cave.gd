class_name Cave
extends Node3D
## The cave under the cottonwood. It was sculpted in one piece (tools/world/cave.py). This puts in the water, the roots, what grows on
## them, the people who were here before, and the cable he laid. It stands far above the farm, out of sight, and only while you are in it.
const O := Vector3(0, 170, 0)
const WELL := -3.02       # where the water is in the flooded shaft, the stream and the sink
const BROOK := -5.50
const SINK := -7.30
const ROOT := Vector3(20.3, -7.0, -79.9)   # the foot of the climb
const UPWARD := [Vector3(20.25, -6.9, -80.2), Vector3(20.2, -4.6, -80.4), Vector3(20.7, -1.2, -81.4), Vector3(20.2, 2.4, -81.0), Vector3(20.5, 5.8, -81.7), Vector3(20.4, 8.2, -81.6)]
# which of them, where, and which way it faced when the water got to it
const PEOPLE := [[0, -5.4, -36.0, 60.0], [1, -5.2, -41.0, 95.0], [3, 1.0, -34.6, 200.0], [2, 9.6, -37.4, -40.0], [4, 11.6, -41.0, -95.0], [5, 8.9, -43.6, 10.0], [6, -4.4, -47.6, 120.0], [1, -2.7, -51.0, 150.0], [0, 1.4, -52.6, 180.0], [2, 5.2, -52.6, 200.0], [4, 12.6, -48.6, -80.0], [3, 7.4, -36.9, 15.0]]
var W: Node3D
var J: Dictionary
var F: PackedFloat32Array
var fx := 0.0
var fz := 0.0
var fr := 0.2
var nx := 0
var nz := 0
var rock_m: ShaderMaterial
var body_m: ShaderMaterial
var root_m: StandardMaterial3D
var ear_m: ShaderMaterial
var water: Array = []     # [the material, the height]
var people: Array = []    # in the big room. They turn when it is dark
var ranks: Array = []     # round the sink
var planks: Array = []
var rail: StaticBody3D
var falls: Array = []     # [where the water lands, the node, its loop]
var boots: Node3D
var clock := 0.0
var rings := 0
var said := Vector4(0, -999, 0, 0)
func at(x: float, y: float, z: float) -> Vector3: return O + Vector3(x, y, z)
static func holds(p: Vector3) -> bool: return p.y > 140.0
## The ground, in the world, under a place in the world.
func ground(x: float, z: float) -> float:
	var u := clampf((x - O.x - fx) / fr, 0.0, nx - 1.001); var v := clampf((z - O.z - fz) / fr, 0.0, nz - 1.001); var i := int(u); var j := int(v); var s := 0.0; var w := 0.0
	for a in 2: for b in 2:
		var h: float = F[(j + b) * nx + i + a]; var k := (u - i if a else 1.0 - u + i) * (v - j if b else 1.0 - v + j) + 0.0001; if h > -40.0: s += h * k; w += k
	return O.y + (s / w if w > 0.001 else -7.0)
func wet(p: Vector3) -> bool: var z := p.z - O.z; return z < -40.5 and z > -49.5 and ground(p.x, p.z) < O.y + BROOK - 0.03
func build(w: Node3D) -> void:
	W = w; position = O; J = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/cave.json")); var b := FileAccess.get_file_as_bytes("res://assets/world/cave_floor.bin"); fx = b.decode_float(0); fz = b.decode_float(4); fr = b.decode_float(8); nx = b.decode_s32(12); nz = b.decode_s32(16); F = b.slice(20).to_float32_array()
	rock_m = ShaderMaterial.new(); rock_m.shader = load("res://shaders/cave.gdshader")
	for q in [["tex", "cave_rock_d"], ["nrm", "cave_rock_n"], ["bed", "cave_bed_d"], ["bedn", "cave_bed_n"]]: rock_m.set_shader_parameter(q[0], Mats.tex(q[1] + ".jpg"))
	body_m = rock_m.duplicate(); body_m.set_shader_parameter("body", 1.0); body_m.set_shader_parameter("scale", 1.5); body_m.set_shader_parameter("tint", Color(0.92, 0.89, 0.83)); body_m.set_shader_parameter("depth", 0.7); body_m.set_shader_parameter("wetness", 0.35)
	root_m = StandardMaterial3D.new(); root_m.albedo_texture = Mats.tex("bark_brown_02_d.jpg"); root_m.normal_enabled = true; root_m.normal_texture = Mats.tex("bark_brown_02_n.jpg"); root_m.albedo_color = Color(0.80, 0.68, 0.58); root_m.roughness = 0.62; root_m.vertex_color_use_as_albedo = false
	ear_m = ShaderMaterial.new(); ear_m.shader = load("res://shaders/ear.gdshader"); ear_m.set_shader_parameter("skin", load("res://assets/creatures/tex/skin_old_caucasian_male_d.jpg"))
	var g: Node3D = load("res://assets/world/cave.glb").instantiate(); add_child(g)
	for m in g.find_children("*", "MeshInstance3D", true, false):
		if m.name == "solid":
			var sh: ConcavePolygonShape3D = m.mesh.create_trimesh_shape(); sh.backface_collision = true; var sb := StaticBody3D.new(); var cs := CollisionShape3D.new(); cs.shape = sh; sb.add_child(cs); add_child(sb); m.queue_free()
		elif m.name.begins_with("shade"): m.material_override = Mats.dark(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY   # seen from behind, so that no wall ever shades itself
		else: m.material_override = rock_m; m.visibility_range_end = 42.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var r: Node3D = load("res://assets/world/cave_roots.glb").instantiate(); add_child(r); for m in r.find_children("*", "MeshInstance3D", true, false): m.material_override = root_m; m.visibility_range_end = 26.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if Game.sets.quality > 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stone(); _ears(); _water(); _people(); _entrance(); _cable()
# ---------------------------------------------------------------- what the water has made
static var spikes: Array = []
static func spike(v: int) -> ArrayMesh:   # one metre long, one metre round the top, pointing down. Four of them, none of them straight
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0); var R := RandomNumberGenerator.new(); R.seed = 90 + v; var P: Array = []; var n := 6; var k := 6
	for i in k + 1:
		var t := float(i) / k; var r: float = (1.0 - t) ** float([1.15, 0.8, 1.5, 0.95][v]) * 0.94 + 0.06; var o := Vector2(R.randfn(0, 0.10), R.randfn(0, 0.10)) * t; var row: Array = []; if i == k: r = 0.03
		for j in n: var a := TAU * j / n; var q: float = r * (1.0 + 0.13 * sin(a * 3.0 + v + t * 5.0) + R.randfn(0, 0.05)); row.append(Vector3(cos(a) * q + o.x, -t, sin(a) * q + o.y))
		P.append(row)
	for i in k: for j in n:
		var q := [P[i][j], P[i][(j + 1) % n], P[i + 1][(j + 1) % n], P[i + 1][j]]; for e in [0, 2, 1, 0, 3, 2]: st.set_color(Color(1, 1, 1)); st.add_vertex(q[e])
	st.index(); st.generate_normals(); return st.commit()
## Many copies of one thing, kept in groups, so that the ones behind you cost nothing.
func many(mesh: Mesh, xs: Array, mat: Material, far: float, cell := 7.0) -> void:
	var G := {}
	for x: Transform3D in xs:
		var k := Vector2i(floori(x.origin.x / cell), floori(x.origin.z / cell))
		if not G.has(k): G[k] = []
		G[k].append(x)
	for k in G:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; var L: Array = G[k]; var c := Vector3.ZERO; for x in L: c += x.origin / L.size()
		mm.instance_count = L.size(); for i in L.size(): mm.set_instance_transform(i, Transform3D(L[i].basis, L[i].origin - c))
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = mat; add_child(n); n.position = c; n.visibility_range_end = far; n.visibility_range_end_margin = 2.0; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _stone() -> void:
	if spikes.is_empty(): for i in 4: spikes.append(spike(i))
	var X := [[], [], [], []]
	for q in J.up: X[int(q[5])].append(Transform3D(Basis(Vector3.UP, q[6]).scaled_local(Vector3(q[4], q[3], q[4])), Vector3(q[0], q[1], q[2])))
	for q in J.stub: X[int(q[5])].append(Transform3D(Basis(Vector3.RIGHT, PI).scaled_local(Vector3(q[4], q[3], q[4])), Vector3(q[0], q[1], q[2])))
	for i in 4: many(spikes[i], X[i], rock_m, 15.0)
func _ears() -> void:
	var e: Mesh = load("res://assets/world/cave_ear.glb").instantiate().find_children("*", "MeshInstance3D", true, false)[0].mesh; var X: Array = []
	for q in J.ears: var s: float = q[12]; X.append(Transform3D(Basis(Vector3(q[3], q[4], q[5]) * s, Vector3(q[6], q[7], q[8]) * s, Vector3(q[9], q[10], q[11]) * s), Vector3(q[0], q[1], q[2])))
	many(e, X, ear_m, 10.0, 5.0)
# ---------------------------------------------------------------- water
func _pool(c: Vector3, s: Vector2, clear: float) -> ShaderMaterial:
	var n := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = s; n.mesh = q; var m := ShaderMaterial.new(); m.shader = load("res://shaders/still.gdshader"); m.set_shader_parameter("clear", clear); var z: PackedVector4Array = []; z.resize(6); m.set_shader_parameter("ring", z); n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); n.position = c; water.append([m, z]); return m
const FALL := """shader_type spatial; render_mode cull_disabled, depth_draw_never, shadows_disabled; float h(float x){ return fract(sin(x*127.1)*43758.5453); } float n(float x){ float i=floor(x); float f=fract(x); f=f*f*(3.0-2.0*f); return mix(h(i),h(i+1.0),f); }
void fragment(){ float y=UV.y*6.0-TIME*3.2; float w=0.30+0.24*n(y*1.7); float x=abs(UV.x-0.5+0.13*(n(y*0.9+7.0)-0.5))*2.0; float bead=smoothstep(0.35,0.8,n(y*3.1)*0.6+n(y*8.3)*0.5); float a=smoothstep(w,w*0.15,x)*mix(0.10,0.85,bead); ALBEDO=vec3(0.62,0.68,0.70); ROUGHNESS=0.08; SPECULAR=0.8; ALPHA=clamp(a,0.0,1.0)*0.55; BACKLIGHT=vec3(0.6); }"""
func _water() -> void:
	_pool(Vector3(0, WELL, -12.0), Vector2(7.4, 10.0), 0.62); _pool(Vector3(3.5, BROOK, -45.0), Vector2(25.0, 9.0), 0.45); _pool(Vector3(13, SINK, -78), Vector2(11.0, 11.0), 0.12)
	var sh := Shader.new(); sh.code = FALL; var m := ShaderMaterial.new(); m.shader = sh
	for q in J.falls:   # a thread of water, and the only noise down here that isn't you
		var low := maxf(q[3], BROOK if q[2] < -40.0 and q[2] > -49.0 else -99.0); var n := Node3D.new(); add_child(n); n.position = Vector3(q[0], low, q[2]); var H: float = q[1] - low
		for a in [0.0, 60.0, 120.0]: var c := MeshInstance3D.new(); var d := QuadMesh.new(); d.size = Vector2(0.075, H); c.mesh = d; c.material_override = m; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(c); c.position.y = H / 2.0; c.rotation_degrees.y = a
		var p := GPUParticles3D.new(); var pm := ParticleProcessMaterial.new(); pm.direction = Vector3.UP; pm.spread = 62.0; pm.initial_velocity_min = 0.5; pm.initial_velocity_max = 1.5; pm.gravity = Vector3(0, -7.0, 0); pm.scale_min = 0.4; pm.scale_max = 1.2; p.process_material = pm; var s := SphereMesh.new(); s.radius = 0.006; s.height = 0.012; s.radial_segments = 4; s.rings = 2; s.material = Mats.plain(Color(0.8, 0.84, 0.86), 0.05); p.draw_pass_1 = s; p.amount = 22; p.lifetime = 0.45; n.add_child(p); p.position.y = 0.02
		if q[2] > -40.0 or q[2] < -49.0: var pu := CylinderMesh.new(); pu.top_radius = 0.42; pu.bottom_radius = 0.42; pu.height = 0.012; var pn := MeshInstance3D.new(); pn.mesh = pu; pn.material_override = Mats.plain(Color(0.03, 0.032, 0.03), 0.06); n.add_child(pn); pn.position.y = 0.035
		falls.append([O + Vector3(q[0], low, q[2]), n, Snd.loop_at("trickle", n, 1.0, 11.0)])
## A ring on the nearest water. How hard, 0 to 1.
func ring(p: Vector3, hard: float) -> void:
	var l := p - O; for w in water: var z: PackedVector4Array = w[1]; z[rings % 6] = Vector4(l.x + O.x, l.z + O.z, clock, hard); w[0].set_shader_parameter("ring", z)
	rings += 1
## Everything down here that has ears turns them.
func heard(p: Vector3, loud: float) -> void: if loud > said.w * 0.8: said = Vector4(p.x, p.y, p.z, loud)
func _process(dt: float) -> void:
	var c := get_viewport().get_camera_3d(); visible = c != null and holds(c.global_position); clock += dt; said.w = maxf(0.0, said.w - dt * (0.28 + said.w * 0.25)); ear_m.set_shader_parameter("heard", said); for w in water: w[0].set_shader_parameter("clock", clock)
func shelter(p: Vector3) -> float:   # how much of you the falling water hides
	var s := 0.0; for f in falls: s = maxf(s, smoothstep(4.4, 1.5, Vector2(p.x - f[0].x, p.z - f[0].z).length()))
	return s
func rooted(p: Vector3) -> int:   # are you close enough to the roots for them to hear you?
	for i in J.patches.size(): var q: Array = J.patches[i]; if Vector2(p.x - O.x - q[0], p.z - O.z - q[2]).length() < q[3] + 1.15: return i
	return -1
# ---------------------------------------------------------------- who was here before
func person(v: int, x: float, z: float, yaw: float, solid := true) -> MeshInstance3D:
	if stone.is_empty():
		var g: Node3D = load("res://assets/world/cave_people.glb").instantiate()
		for m in g.find_children("*", "MeshInstance3D", true, false): stone[int(String(m.name).split("_")[1])] = m.mesh
		g.free()
	var n := MeshInstance3D.new(); n.mesh = stone[v]; n.material_override = body_m; add_child(n); n.position = Vector3(x, ground(x + O.x, z + O.z) - O.y - 0.03, z); n.rotation_degrees.y = yaw; n.scale = Vector3.ONE * (1.0 + 0.05 * sin(x * 7.0 + z)); n.visibility_range_end = 24.0
	if solid: var b := StaticBody3D.new(); var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.27; s.height = 1.7; c.shape = s; c.position.y = 0.86; b.add_child(c); n.add_child(b)
	return n
static var stone := {}
func _people() -> void:
	for q in PEOPLE: people.append(person(q[0], q[1], q[2], q[3]))
	for i in 20:   # all the way round the sink, with their backs to the rock
		var a := deg_to_rad(-90.0 + 18.0 * i + 6.0 * sin(i * 2.3)); var d := Vector2(cos(a), sin(a)); if absf(wrapf(rad_to_deg(a) - 90.0, -180, 180)) < 21.0 or absf(wrapf(rad_to_deg(a) + 90.0, -180, 180)) < 24.0 or absf(wrapf(rad_to_deg(a) + 16.0, -180, 180)) < 22.0: continue   # not in the way in, in front of him, or at the roots
		var r := 8.9; while r > 6.6 and F[int((-78.0 + d.y * (r + 0.35) - fz) / fr) * nx + int((13.0 + d.x * (r + 0.35) - fx) / fr)] < -40.0: r -= 0.15
		ranks.append(person([0, 1, 3, 2, 5, 4, 6][i % 7], 13.0 + d.x * r, -78.0 + d.y * r, rad_to_deg(atan2(-d.x, -d.y)) + 8.0 * sin(i * 5.1)))
# ---------------------------------------------------------------- the way in
func _solid(c: Vector3, s: Vector3, r := Vector3.ZERO) -> StaticBody3D: var b := StaticBody3D.new(); var k := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = s; k.shape = x; b.add_child(k); add_child(b); b.position = c; b.rotation_degrees = r; return b
func _entrance() -> void:
	var wood: Material = Mats.surface("old_wood"); var R := RandomNumberGenerator.new(); R.seed = 4
	for i in 13: var z := 0.9 - i * 0.56; var y := ground(O.x + 0.05, O.z + z) - O.y; W.boxm(Vector3(1.02, 0.05, 0.27), Vector3(0.05 + R.randf_range(-0.04, 0.04), y + 0.035, z), wood, self, Vector3(R.randf_range(-3, 3), R.randf_range(-5, 5), R.randf_range(-2.5, 2.5)))
	_solid(Vector3(0, 1.0, 1.75), Vector3(3.0, 5.0, 0.3)); W.boxm(Vector3(2.4, 4.2, 0.06), Vector3(0, 1.4, 1.58), Mats.plain(Color(0.10, 0.10, 0.11), 0.97), self)   # the back of the foam
	for x in [-0.66, 0.70]: W.boxm(Vector3(0.11, 2.9, 0.11), Vector3(x, 0.9, 1.0), wood, self, Vector3(0, 0, 3.0 * signf(x)))
	W.boxm(Vector3(1.6, 0.14, 0.13), Vector3(0, 2.25, 1.0), wood, self, Vector3(0, 0, -2.0))
	# three boards over the flooded shaft
	for i in 3: var p := Node3D.new(); add_child(p); p.position = Vector3(-0.31 + i * 0.31, -2.42, -12.1); W.boxm(Vector3(0.28, 0.045, 9.3), Vector3.ZERO, wood, p, Vector3(0, [0.5, -0.4, 0.7][i], [1.0, -1.5, 1.2][i])); planks.append(p)
	rail = StaticBody3D.new(); add_child(rail); for q in [[Vector3(0, -2.47, -12.1), Vector3(1.0, 0.12, 9.4)], [Vector3(-0.72, -1.2, -12.1), Vector3(0.2, 2.6, 8.6)], [Vector3(0.72, -1.2, -12.1), Vector3(0.2, 2.6, 8.6)]]: var k := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = q[1]; k.shape = x; k.position = q[0]; rail.add_child(k)
	boots = W.prop("rubber_boots", O + Vector3(0.52, ground(O.x + 0.52, O.z - 6.9) - O.y + 0.01, -6.9), 12.0, {"s": 0.62, "dead": 1, "par": self}); boots.position = Vector3(0.50, ground(O.x + 0.5, O.z - 6.9) - O.y + 0.01, -6.9)
	_solid(Vector3(0, -1.6, -16.15), Vector3(4.0, 3.0, 0.16)).name = "edge"; get_node("edge").process_mode = Node.PROCESS_MODE_DISABLED   # once you are out of that water you don't go back in
	for i in 24: var a := TAU * i / 24.0; _solid(Vector3(13 + cos(a) * 4.35, -6.2, -78 + sin(a) * 4.35), Vector3(0.16, 2.6, 1.3), Vector3(0, -rad_to_deg(a), 0))
## His microphone cable. It goes where he went, and it is the only thing down here that somebody put here.
const LAY := [[0.55, 1.4], [0.60, -3.0], [0.62, -6.4], [0.45, -8.2], [0.42, -12.0], [0.40, -16.4], [-1.0, -18.4], [-2.0, -20.4], [-2.2, -22.0], [-1.9, -24.0], [-1.3, -25.8], [-1.7, -28.0], [-1.0, -30.2], [-0.3, -32.0], [-0.8, -34.4], [-3.7, -35.6], [-4.3, -37.6], [-3.2, -39.6], [-2.2, -41.4], [-1.7, -43.4], [0.5, -45.0], [2.3, -46.2], [3.9, -47.5], [6.2, -47.2], [8.4, -47.5], [9.5, -49.3], [9.7, -51.3], [10.6, -53.0], [11.4, -54.9], [12.0, -57.4], [11.9, -59.4], [12.7, -61.6], [12.3, -63.6], [12.8, -65.6], [13.0, -68.4], [14.6, -70.6], [17.4, -72.4], [19.4, -75.4], [19.7, -78.6], [18.6, -82.4], [16.4, -84.9], [14.0, -86.4], [13.35, -87.7]]
var line: PackedVector3Array = []
var span: Array = []      # the part of it that goes with the planks
func _cable() -> void:
	var c := Curve3D.new()
	for i in LAY.size():
		var a := Vector3(LAY[i][0], 0, LAY[i][1]); var d := Vector3.ZERO
		if i > 0 and i < LAY.size() - 1: d = (Vector3(LAY[i + 1][0], 0, LAY[i + 1][1]) - Vector3(LAY[i - 1][0], 0, LAY[i - 1][1])) / 6.0
		c.add_point(a, -d, d)
	var L := c.get_baked_length(); var n := int(L / 0.16); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var was: Array = []; var part := 0; var bridge := false
	for i in n + 1:
		var p := c.sample_baked(L * i / n); p.x += 0.05 * sin(i * 0.37) + 0.03 * sin(i * 0.13); var y := ground(p.x + O.x, p.z + O.z) - O.y; if p.z < -7.6 and p.z > -16.3: y = -2.39
		p.y = y + 0.012; line.append(p); var row: Array = []; var t := (c.sample_baked(minf(L, L * i / n + 0.1)) - c.sample_baked(maxf(0.0, L * i / n - 0.1))).normalized(); var s := t.cross(Vector3.UP).normalized()
		for k in 4: var a := TAU * k / 4.0 + 0.78; var o := s * cos(a) + Vector3.UP * sin(a); row.append([p + o * 0.008, o])
		if was.size(): for k in 4: for e in [[was, k], [was, (k + 1) % 4], [row, (k + 1) % 4], [was, k], [row, (k + 1) % 4], [row, k]]: st.set_normal(e[0][e[1]][1]); st.add_vertex(e[0][e[1]][0])
		was = row; part += 1; var over := p.z < -7.6 and p.z > -16.3
		if part > 46 or i == n or over != bridge:
			var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = Mats.plain(Color(0.72, 0.58, 0.20), 0.38); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 13.0; add_child(m)
			if bridge: span.append(m)
			bridge = over; st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); part = 0
## Loose rock, to throw.
func stones() -> void:
	for q in [[-1.6, -27.0], [0.4, -30.6], [-0.9, -33.6], [-3.2, -37.9], [-4.4, -40.0], [3.2, -38.2], [5.4, -40.4], [2.9, -47.9], [7.6, -46.4], [9.9, -50.4], [6.3, -51.9]]:
		var r := RigidBody3D.new(); r.mass = 0.7; r.freeze = true; r.contact_monitor = true; r.max_contacts_reported = 2; r.continuous_cd = true; r.angular_damp = 1.5; r.body_entered.connect(W._hit.bind(r)); r.set_meta("metal", false); r.set_meta("prompt", "Pick up"); r.set_meta("grab", true); r.collision_layer = 4 | 2; r.collision_mask = 1 | 4; var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = 0.055; c.shape = s; r.add_child(c)
		var m := MeshInstance3D.new(); var b := SphereMesh.new(); b.radius = 0.06; b.height = 0.095; b.radial_segments = 7; b.rings = 4; m.mesh = b; m.material_override = body_m; m.rotation_degrees = Vector3(q[0] * 40.0, q[1] * 30.0, 0); r.add_child(m); add_child(r); r.position = Vector3(q[0], ground(q[0] + O.x, q[1] + O.z) - O.y + 0.05, q[1])
