extends Node3D
## The farm. Built from generated geometry, real elevation and scanned props.
const HOUSE_Y := 0.5
const UP := 3.42
const CEL := -2.1
const Y0 := -0.75        # the lawn at the front door
const YP := -1.5         # the ground under the porch
const MC := 0.6691306    # the map is turned 48 degrees to put the house square
const MS := 0.7431448
var lay: Dictionary
var H: PackedFloat32Array
var M: PackedByteArray
var K: PackedFloat32Array   # metres from the old track and from the footpath, two numbers a cell
var woods: Woods
var story: Node
var dims: Dictionary
var env: Environment
var corn: Array = []
var we: WorldEnvironment
var sun: DirectionalLight3D
var sky: ShaderMaterial
var doors := {}
var lamps := {}
var power := false
var things := {}
var fog: MultiMeshInstance3D
var fogm: ShaderMaterial
var fog_pts: PackedVector3Array = []
var fog_mul := 1.0
var indoor := 0.0
var zoned := {}
var zone_t := 0.0
var tod := "dusk"
var cur := {}
var hides: Array = []
var barn_x: Transform3D
var shed_x: Transform3D
var grass: Node3D
var loose: Array = []
var trees_far: Array = []
var trees_near: Array = []
var ptex: Array = []
var maple: Node3D
var sheets: Array = []
var cat: Node3D
var cat2: Node3D
var photo_q: MeshInstance3D
var homestead: Homestead
const TOD := {
	"night": {"top": Color(0.006, 0.009, 0.02), "hor": Color(0.026, 0.032, 0.046), "stars": 1.0, "clouds": 0.42, "moon": 1.0, "glow": 0.0, "lc": Color(0.55, 0.67, 0.95), "le": 0.62, "ac": Color(0.24, 0.29, 0.40), "ae": 0.62, "fc": Color(0.040, 0.050, 0.068), "fd": 0.026, "card": Color(0.035, 0.042, 0.055), "ca": 0.12, "day": 0.0, "ins": 1.0, "dir": Vector3(-0.55, 0.62, -0.56)},
	"deep": {"top": Color(0.004, 0.006, 0.012), "hor": Color(0.022, 0.027, 0.036), "stars": 0.0, "clouds": 0.9, "moon": 0.35, "glow": 0.0, "lc": Color(0.55, 0.67, 0.92), "le": 0.40, "ac": Color(0.24, 0.28, 0.37), "ae": 0.62, "fc": Color(0.036, 0.044, 0.057), "fd": 0.052, "card": Color(0.034, 0.041, 0.052), "ca": 0.24, "day": 0.0, "ins": 0.7, "dir": Vector3(-0.35, 0.8, -0.48)},
	"dawn": {"top": Color(0.30, 0.355, 0.41), "hor": Color(0.43, 0.48, 0.52), "stars": 0.0, "clouds": 0.95, "moon": 0.0, "glow": 0.0, "lc": Color(0.80, 0.88, 1.0), "le": 0.30, "ac": Color(0.52, 0.60, 0.70), "ae": 0.62, "fc": Color(0.34, 0.385, 0.425), "fd": 0.046, "card": Color(0.37, 0.42, 0.46), "ca": 0.20, "day": 0.55, "ins": 0.0, "dir": Vector3(0.70, 0.42, -0.58)},
	"dusk": {"top": Color(0.10, 0.13, 0.20), "hor": Color(0.36, 0.30, 0.30), "stars": 0.15, "clouds": 0.55, "moon": 0.0, "glow": 0.5, "lc": Color(1.0, 0.66, 0.44), "le": 1.05, "ac": Color(0.45, 0.47, 0.56), "ae": 0.72, "fc": Color(0.27, 0.255, 0.28), "fd": 0.017, "card": Color(0.22, 0.21, 0.23), "ca": 0.10, "day": 0.35, "ins": 0.85, "dir": Vector3(-0.86, 0.17, 0.35)},
	"day": {"top": Color(0.46, 0.55, 0.66), "hor": Color(0.70, 0.73, 0.76), "stars": 0.0, "clouds": 0.75, "moon": 0.0, "glow": 0.35, "lc": Color(1.0, 0.95, 0.87), "le": 1.15, "ac": Color(0.72, 0.78, 0.88), "ae": 0.85, "fc": Color(0.66, 0.69, 0.72), "fd": 0.010, "card": Color(0.60, 0.63, 0.66), "ca": 0.12, "day": 1.0, "ins": 0.0, "dir": Vector3(0.55, 0.55, 0.62)},
	"clear": {"top": Color(0.20, 0.38, 0.66), "hor": Color(0.62, 0.70, 0.78), "stars": 0.0, "clouds": 0.25, "moon": 0.0, "glow": 0.6, "lc": Color(1.0, 0.89, 0.72), "le": 1.9, "ac": Color(0.74, 0.79, 0.88), "ae": 0.80, "fc": Color(0.62, 0.68, 0.74), "fd": 0.0005, "card": Color(0.7, 0.72, 0.75), "ca": 0.0, "day": 1.0, "ins": 0.0, "dir": Vector3(-0.30, 0.50, 0.81)}}
func build(progress: Callable) -> void:
	Game.world = self; lay = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/layout.json")); H = FileAccess.get_file_as_bytes("res://assets/world/heights.bin").to_float32_array(); M = FileAccess.get_file_as_bytes("res://assets/world/mask.bin"); _paths(); dims = JSON.parse_string(FileAccess.get_file_as_string("res://assets/props/dims.json"))
	_sky(); set_tod("dusk", 0.0)
	await progress.call(0.08, "Reading the ground")
	_ground(); await progress.call(0.2, "Raising the barn")
	_buildings(); await progress.call(0.38, "Hanging the doors")
	_doors(); await progress.call(0.46, "Setting the table")
	_furnish(); await progress.call(0.66, "Planting the field")
	_plants(); await progress.call(0.86, "Lighting nothing")
	_yard(); _treeline(); _lamps(); homestead = Homestead.new(); add_child(homestead); homestead.setup(self); woods = Woods.new(); add_child(woods); woods.setup(self); _fog(); quality(); await progress.call(0.94, "Listening")
# ---- queries
func ground(x: float, z: float) -> float:
	var u := clampf(x + 160.0, 0.0, 319.0); var v := clampf(z + 140.0, 0.0, 319.0); var i := int(u); var j := int(v); var fu := u - i; var fv := v - j; var k := j * 321 + i
	return lerpf(lerpf(H[k], H[k + 1], fu), lerpf(H[k + 321], H[k + 322], fu), fv)
func mask(x: float, z: float) -> Color:
	var i := clampi(roundi(x + 160.0), 0, 320); var j := clampi(roundi(z + 140.0), 0, 320); var k := (j * 321 + i) * 4; return Color8(M[k], M[k + 1], M[k + 2], M[k + 3])
func _paths() -> void:
	var by := FileAccess.get_file_as_bytes("res://assets/world/paths.bin"); K.resize(321 * 321 * 2); for i in K.size(): K[i] = by.decode_half(i * 2)
	things.paths = ImageTexture.create_from_image(Image.create_from_data(321, 321, false, Image.FORMAT_RGH, by))
## Metres from the middle of the old track through the woods. Negative on the house side.
func track(x: float, z: float) -> float:
	var i := clampi(roundi(x + 160.0), 0, 320); var j := clampi(roundi(z + 140.0), 0, 320); return K[(j * 321 + i) * 2]
func foot(x: float, z: float) -> float:
	var i := clampi(roundi(x + 160.0), 0, 320); var j := clampi(roundi(z + 140.0), 0, 320); return absf(K[(j * 321 + i) * 2 + 1])
func on(x: float, z: float, up := 0.0) -> Vector3: return Vector3(x, ground(x, z) + up, z)
## Map position: metres east and south of the house, as read off the satellite picture.
func at(x: float, z: float, up := 0.0) -> Vector3: return on(x * MC - z * MS + 1.7, x * MS + z * MC, up)
func space_at(p: Vector3) -> String:
	if p.x > -5.4 and p.x < 8.75 and p.z > -4.1 and p.z < 4.15 and p.y < 6.2:
		if p.x > 2.0 and p.z > 1.35: return "crawl" if p.y < 0.35 else "porch"
		if p.y < 0.1: return "cellar"
		if p.x > -2.0 and p.x < 0.2: return "hall"
		if p.y > 3.0 and p.x > 0.2 and p.x < 2.8 and p.z > -1.0 and p.z < 1.3: return "bath"
		if p.x > 0.2 and p.x < 1.8 and p.z > 1.3: return "closet"
		return "room"
	var b: Vector3 = barn_x.affine_inverse() * p
	if absf(b.x) < 11 and absf(b.z) < 6.4: return "barn" if b.y > 2.5 else ("stable" if b.z < 4.4 else "porch")
	var s: Vector3 = shed_x.affine_inverse() * p
	if absf(s.x) < 3.7 and absf(s.z) < 2.4 and s.y < 3: return "shed"
	if woods and woods.in_smoke(p): return "shed"
	if p.x < -15.0 and p.z < -14.0: var q: Vector3 = things.cottage.transform.affine_inverse() * p; if q.x > -4.6 and q.x < 4.6 and q.z > 2.1 and q.z < 4.2: return "porch"
	var m := mask(p.x, p.z)
	if p.z < -28.0 and p.x < 95.0 and (m.b > 0.4 or absf(track(p.x, p.z)) < 3.5) or m.b > 0.6 and Vector2(p.x - 16.0, p.z - 9.0).length() > 9.0: return "woods"
	return "field" if m.g > 0.5 else "yard"
func surface_at(p: Vector3) -> String:
	match space_at(p):
		"cellar": return "stone"
		"room", "hall", "closet", "bath": return "wood"
		"barn": return "hay" if randf() < 0.35 else "wood"
		"stable": return "hay"
		"shed": return "stone"
		"porch": return "wood" if p.x > -15.0 or p.z > -10.0 else "stone"
		"crawl": return "gravel"
	if absf(p.x + 0.9) < 1.15 and p.z > 4.0 and p.z < 7.5 or p.x > 2.2 and p.x < 3.6 and p.z > 4.0 and p.z < 6.2 or p.z > 7.45 and p.z < 9.2 and p.x > -3.5 and p.x < 5.5: return "stone"
	var m := mask(p.x, p.z)
	if m.r > 0.5: return "gravel"
	if m.g > 0.5: return "corn"
	return "leaves" if m.b > 0.4 or randf() < 0.18 else "grass"
func paved(x: float, z: float) -> bool:   # nothing grows here
	if x > -6.0 and x < 9.1 and z > -9.6 and z < 4.4 or x > 4.3 and x < 9.0 and z > -10.6 and z < 0.0 or x > -2.15 and x < 3.7 and z > 4.0 and z < 7.5 or x > -3.5 and x < 5.5 and z > 7.4 and z < 9.25 or x > 5.4 and x < 11.4 and z > 7.35 and z < 8.2: return true
	var p := Vector2(x, z); for s in [[Vector2(2.6, 9.2), Vector2(-5.6, 13.6)], [Vector2(-3.0, 8.6), Vector2(-12.6, 10.3)]]: if Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < 0.34: return true
	var b: Vector3 = barn_x.affine_inverse() * Vector3(x, 0, z); if absf(b.x) < 11.2 and absf(b.z) < 6.5 or b.x > -11.8 and b.x < 13.5 and b.z > 6.0 and b.z < 9.4: return true
	if absf(x - 22.35) < 2.3 and absf(z - 3.75) < 2.25: return true
	for k in ["wagon", "cottage"]:
		if things.has(k): var q: Vector3 = things[k].transform.affine_inverse() * Vector3(x, 0, z); if k == "wagon" and absf(q.x) < 3.95 and absf(q.z) < 2.9 or k == "cottage" and (q.x > -4.8 and q.x < 8.9 and absf(q.z) < 2.35 or q.x > -4.8 and q.x < 4.7 and q.z > 0.0 and q.z < 4.35): return true
	return false
func inside(p: Vector3) -> bool: return space_at(p) in ["room", "hall", "closet", "bath", "cellar"]
# ---- sky and light
func _sky() -> void:
	env = Environment.new(); sky = ShaderMaterial.new(); sky.shader = load("res://shaders/sky.gdshader"); var s := Sky.new(); s.sky_material = sky; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.45; env.fog_enabled = true; env.fog_sky_affect = 0.75; env.fog_height = 3.0; env.fog_height_density = 0.035; env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_bloom = 0.04; env.glow_hdr_threshold = 0.95
	we = WorldEnvironment.new(); we.environment = env; add_child(we)
	sun = DirectionalLight3D.new(); sun.shadow_enabled = true; sun.shadow_blur = 1.4; sun.directional_shadow_blend_splits = true; sun.shadow_normal_bias = 1.4; add_child(sun)
func quality() -> void:
	var q: int = Game.sets.quality; var vp := get_viewport(); var fwd := RenderingServer.get_current_rendering_method() == "forward_plus"
	vp.scaling_3d_scale = [0.55, 0.72, 0.9, 1.0][q]; vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if q == 0 else (DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q < 3 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS); sun.directional_shadow_max_distance = [28.0, 45.0, 70.0, 110.0][q]
	env.volumetric_fog_enabled = fwd and q >= 2; env.ssao_enabled = fwd and q >= 2; env.ssao_intensity = 2.2; env.ssil_enabled = fwd and q >= 3; env.ssr_enabled = fwd and q >= 3; env.sdfgi_enabled = false; env.glow_enabled = q > 0
	if fog: fog.multimesh.visible_instance_count = [22, 40, 34 if env.volumetric_fog_enabled else 60, 40 if env.volumetric_fog_enabled else 80][q]
	if grass: grass.set_quality(q)
	near_in = [8.5, 10.0, 17.0, 20.0][q]
	for n in soft: if is_instance_valid(n): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for n in tiny: if is_instance_valid(n): n.visibility_range_end = tiny[n] * [0.5, 0.65, 1.0, 1.2][q]
	env.tonemap_exposure = 1.45 * Game.sets.bright
var far_e := 0.0
func far_trees() -> void:   # past this the fog has already taken them
	var e: float = {"deep": 84.0, "night": 130.0, "dawn": 84.0}.get(tod, 260.0) / clampf(fog_mul, 0.5, 2.0); if is_equal_approx(e, far_e): return
	far_e = e; for m in trees_far: if is_instance_valid(m): m.visibility_range_end = e
func far_corn(v: bool) -> void: for c in corn: c.visibility_range_end = 500.0 if v else (36.0 if tod == "deep" else 58.0)
var _far := {}
var near_in := 17.0      # how close you must be before the rooms are drawn through the windows
var soft: Array = []     # leaves and corn, which only throw shadows on the higher settings
func quality_photo(v: bool) -> void:
	for k in ["suv", "truck"]: things[k].visible = not v
	if v and _far.is_empty():   # from the plane, nothing may drop out with distance
		for n in find_children("*", "GeometryInstance3D", true, false): if n.visibility_range_end > 0.0 and (n is MultiMeshInstance3D or n.get_aabb().size.length() > 1.2): _far[n] = n.visibility_range_end; n.visibility_range_end = 0.0
	elif not v:
		for n in _far: if is_instance_valid(n): n.visibility_range_end = _far[n]
		_far.clear(); far_e = 0.0; far_trees()
	far_corn(v)   # long shadows and no haze for the aerial camera
	if v: sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; sun.directional_shadow_max_distance = 340.0; env.volumetric_fog_enabled = false; env.fog_height_density = 0.0
	else: env.fog_height_density = 0.035; quality()
func set_tod(n: String, secs := 0.0) -> void:
	tod = n; var t: Dictionary = TOD[n]
	if secs <= 0.0: cur = t.duplicate(); _apply(); return
	var a := cur.duplicate(); var tw := create_tween(); tw.tween_method(func(k: float):
		for q in t: cur[q] = lerp(a[q], t[q], k)
		_apply(), 0.0, 1.0, secs)
func _apply() -> void:
	sky.set_shader_parameter("top", cur.top); sky.set_shader_parameter("hor", cur.hor); sky.set_shader_parameter("stars", cur.stars); sky.set_shader_parameter("clouds", cur.clouds); sky.set_shader_parameter("moon", cur.moon); sky.set_shader_parameter("sun_glow", cur.glow); sky.set_shader_parameter("moon_dir", Vector3(cur.dir).rotated(Vector3.UP, deg_to_rad(-48.0)))
	sun.light_color = cur.lc; sun.light_energy = cur.le; sun.look_at_from_position(Vector3(cur.dir).rotated(Vector3.UP, deg_to_rad(-48.0)) * 50.0, Vector3.ZERO); _amb()
	env.fog_light_color = cur.fc; env.fog_density = cur.fd * fog_mul; env.volumetric_fog_albedo = Color(0.85, 0.88, 0.92); env.volumetric_fog_density = cur.fd * 0.55 * fog_mul; env.volumetric_fog_length = 48.0; env.volumetric_fog_ambient_inject = 0.25; env.volumetric_fog_anisotropy = 0.35
	if things.has("ridge"): things.ridge.set_shader_parameter("hor", cur.hor); things.ridge.set_shader_parameter("day", cur.day)
	Snd.day = cur.day; Snd.insects = cur.ins; far_corn(false); far_trees()
	if fogm: fogm.set_shader_parameter("col", cur.card); fogm.set_shader_parameter("amount", cur.ca * fog_mul)
	var sl: StandardMaterial3D = Mats.surface("slit"); sl.albedo_color = Color(cur.hor.r, cur.hor.g, cur.hor.b) * (2.2 if cur.day < 0.2 else 1.1); sl.albedo_color.a = 1.0
func _amb() -> void:   # indoors the sky has no say
	env.ambient_light_color = cur.ac.lerp(Color(0.34, 0.33, 0.32), indoor * 0.8); env.ambient_light_energy = cur.ae * lerpf(1.0, 0.55, indoor)
## Only the floor you are on is drawn, plus whatever can be seen from it.
func zone_of(p: Vector3) -> String:
	if p.x > -5.6 and p.x < 9.0 and p.z > -4.3 and p.z < 4.3:
		if p.y < 0.35 and p.x > 2.0 and p.z > 1.3: return "yard"
		return "cellar" if p.y < 0.1 else ("ground" if p.y < 3.2 else "upper")
	var s := space_at(p)
	return {"barn": "loft", "stable": "stable", "shed": "shed", "cellar": "cellar"}.get(s, "yard")
func put_zone(n: Node3D, z: String) -> void:
	if not zoned.has(z): zoned[z] = []
	zoned[z].append(n)
func _zones(c: Vector3) -> void:
	var z := zone_of(c); var v := {"yard": true}; var dh := Vector2(c.x, c.z).length(); var db := (barn_x.affine_inverse() * c); var ds := (shed_x.affine_inverse() * c); v[z] = true
	match z:
		"ground": v["upper"] = c.x < 0.4 and c.x > -2.1 or c.z > 1.3 and c.x > 2.0; v["cellar"] = doors.cellar.is_open and c.x < 0.4; v["yard"] = true
		"upper": v["ground"] = c.x < 0.4 and c.x > -2.1 or c.z > 1.3 and c.x > 2.0
		"cellar": v["yard"] = doors.crawl.is_open; v["ground"] = doors.cellar.is_open and c.z > -1.0 and c.x < 0.3
		"yard": v["ground"] = dh < near_in; v["upper"] = dh < near_in; v["cellar"] = doors.crawl.is_open and dh < 13.0
	v["stable"] = v.has("stable") or (z in ["yard", "loft"] and absf(db.x) < 18 and absf(db.z) < 15); v["loft"] = v.has("loft") or (z in ["yard", "stable"] and absf(db.x) < 16 and absf(db.z) < 14); v["shed"] = v.has("shed") or (z in ["yard", "ground", "upper"] and Vector2(ds.x, ds.z).length() < 15.0)
	for k in zoned:
		var on_: bool = v.get(k, false)
		for n in zoned[k]: if is_instance_valid(n) and n.visible != on_: n.visible = on_
	if grass: grass.visible = z in ["yard", "shed", "stable"] or (z == "ground" and dh > 3.0) or z == "loft"
# ---- buildings
func _glb(n: String) -> Node3D:
	var g: Node3D = load("res://assets/world/%s.glb" % n).instantiate()
	for c in g.find_children("*", "CollisionShape3D", true, false): if c.shape is ConcavePolygonShape3D: c.shape.backface_collision = true   # solid from both sides
	return g
func _ground() -> void:
	var t := _glb("terrain"); add_child(t); var m := ShaderMaterial.new(); m.shader = load("res://shaders/terrain.gdshader")
	for k in _pairs({"grass": "leafy_grass", "leaf": "forest_leaves_03", "road": "gravel_road", "soil": "dry_mud_field_001", "mud": "brown_mud_leaves_01"}): m.set_shader_parameter(k[0] + "_d", Mats.tex(k[1] + "_d.jpg")); m.set_shader_parameter(k[0] + "_n", Mats.tex(k[1] + "_n.jpg"))
	things.terrain = m; m.set_shader_parameter("paths", things.paths)
	for o in t.find_children("*", "MeshInstance3D", true, false): o.set_surface_override_material(0, m); o.create_trimesh_collision()
	var b := StaticBody3D.new(); add_child(b); b.name = "Limits"   # soft limits, out in the fog
	var L := [at(88, 104), at(88, -70), at(40, -98), Vector3(86, 0, -62), Vector3(80.5, 0, -66), Vector3(78.5, 0, -86)]; for q in range(6, lay.trail.size(), 6): var tq: Array = lay.trail[q]; if tq[0] < 76.0 and tq[0] > -74.0: var uq: Array = lay.trail[maxi(q - 1, 0)]; var dq := Vector2(uq[0] - tq[0], uq[2] - tq[2]).normalized(); L.append(Vector3(tq[0] + dq.y * 18.5, 0, tq[2] - dq.x * 18.5))
	L += [Vector3(-79.0, 0, -44), Vector3(-76.5, 0, -22), at(-68, 104), at(88, 104)]; things.limits = L
	for i in L.size() - 1:
		var p: Vector3 = L[i]; var q: Vector3 = L[i + 1]; p.y = 0; q.y = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(p.distance_to(q) + 0.6, 44, 0.6); c.shape = s; c.position = (p + q) / 2; c.rotation.y = -atan2(q.z - p.z, q.x - p.x); b.add_child(c)
func _buildings() -> void:
	var h := _glb("house"); add_child(h); Mats.dress(h)
	for o in h.find_children("House_*", "MeshInstance3D", true, false): if String(o.name).length() >= 9 and String(o.name)[7] == "0" and not String(o.name).ends_with("Y"): put_zone(o, "cellar")
	var b := _glb("barn"); add_child(b); Mats.dress(b); b.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(lay.barn.yaw)), Vector3(lay.barn.x, lay.barn.y, lay.barn.z)); barn_x = b.transform
	var s := _glb("shed"); add_child(s); Mats.dress(s); s.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(lay.shed.yaw)), Vector3(lay.shed.x, lay.shed.y + 0.02, lay.shed.z)); shed_x = s.transform
	var o := _glb("outbuildings"); add_child(o); Mats.dress(o); things.outb = o
	for k in [["Wagon", "wagon"], ["Cottage", "cottage"]]:
		for c in o.find_children(k[0] + "*", "", true, false):
			if c.get_parent() == o: things[k[1]] = c; c.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(lay[k[1]].yaw)), Vector3(lay[k[1]].x, lay[k[1]].y + (0.32 if k[1] == "wagon" else 0.2), lay[k[1]].z))
func hereabouts() -> Vector3: return Game.player.global_position if Game.player else Vector3.ZERO
func barn(p: Vector3) -> Vector3: return barn_x * p
func shed(p: Vector3) -> Vector3: return shed_x * p
func _doors() -> void:
	var ms := {}; var d := _glb("doors")
	for o in d.find_children("*", "MeshInstance3D", true, false): ms[o.name] = o.mesh
	d.free(); var gt := _glb("gate"); for o in gt.find_children("*", "MeshInstance3D", true, false): ms["gate_leaf"] = o.mesh
	gt.free(); things.dm = ms
	var U := UP; var G := HOUSE_Y
	for e in [["front", "door_front", Vector3(-1.4, G, 4.04), 0, 95, Vector3(1, 1, 1)], ["rear", "door_back", Vector3(-1.4, G, -4.04), 0, -95, Vector3.ONE], ["porch", "door_in", Vector3(2.52, G, 1.24), 0, 90, Vector3(1.05, 1.02, 1)], ["living", "door_in", Vector3(-2, G, 2.79), -90, -96, Vector3.ONE], ["study", "door_in", Vector3(-2, G, -3.06), -90, -96, Vector3.ONE], ["pantry", "door_in", Vector3(0.2, G, 2.57), -90, 92, Vector3(0.935, 1, 1)], ["cellar", "door_cellar", Vector3(-1.86, G, -1.40), 0, 100, Vector3.ONE],
		["nell", "door_in", Vector3(-2, U, 2.79), -90, -96, Vector3.ONE], ["parents", "door_in", Vector3(-2, U, -3.06), -90, -96, Vector3.ONE], ["sewing", "door_in", Vector3(0.2, U, -3.06), -90, 92, Vector3.ONE], ["bath", "door_in", Vector3(0.2, U, -0.2), -90, 92, Vector3(0.87, 1, 1)], ["closet", "door_in", Vector3(0.2, U, 2.57), -90, 88, Vector3(0.935, 1, 1)], ["balcony", "door_in", Vector3(2.94, U, 1.24), 0, 90, Vector3.ONE], ["listen", "door_cellar", Vector3(0.2, CEL, -3.06), -90, 95, Vector3(1.21, 1.0, 1.2)], ["back", "gate_leaf", Vector3(5.5, G, -1.01), -90, 95, Vector3(1.48, 1.12, 1.2)], ["spare", "door_in", Vector3(5.5, U, -3.06), -90, 95, Vector3.ONE], ["crawl", "door_plank", Vector3(4.795, CEL, 1.24), 180, -98, Vector3.ONE]]:
		_door(self, e)
	var s := Node3D.new(); add_child(s); s.transform = shed_x; _door(s, ["shed", "door_cellar", Vector3(-0.38, 0.08, -0.2), -90, -100, Vector3(1.21, 1, 1)])
	var b := Node3D.new(); add_child(b); b.transform = barn_x
	for e in [["stable", "door_barn", Vector3(-6.6, 0.02, 4.32), 0, -105, Vector3(1.0, 0.92, 1)], ["stable2", "door_barn", Vector3(-0.6, 0.02, 4.32), 0, -105, Vector3(1.0, 0.92, 1)], ["loftL", "door_barn", Vector3(-2.24, 2.75, -6.4), 0, 105, Vector3(1.86, 1.46, 1)], ["loftR", "door_barn", Vector3(2.24, 2.75, -6.4), 180, -105, Vector3(1.86, 1.46, 1)]]: _door(b, e); doors[e[0]].heavy = true
	doors.rear.hook = _rear; doors.porch.lock = "x"; doors.porch.why = "Painted shut."; doors.front.lock = "housekey"; doors.cellar.lock = "cellarkey"; doors.stable2.lock = "x"; doors.stable2.why = "Nailed from the inside."
	for k in ["loftL", "loftR"]: doors[k].lock = "x"; doors[k].why = "Barred from the inside."
	doors.crawl.lock = "x"; doors.crawl.why = "Bolted, top and bottom, and the bolts are painted over."; doors.crawl.opened.connect(func(): Game.set_flag("hatch"))
func _door(par: Node3D, e: Array) -> void:
	var d := Door.new(); par.add_child(d); d.position = e[2]; d.setup(things.dm[e[1]], e[5], e[3], e[4]); doors[e[0]] = d; d.name = "Door_" + e[0]
	if String(e[0]).begins_with("stable"):   # the ones under the overhang are red
		for m in d.find_children("*", "MeshInstance3D", true, false): for i in m.mesh.get_surface_count(): if m.mesh.surface_get_material(i).resource_name in ["barn_white", "barn_wood"]: m.set_surface_override_material(i, Mats.surface("red_door"))
var rear_mode := "bolt"   # bolt: from the inside only. held: something has the handle. open: anybody
func _rear() -> bool:
	var d: Door = doors.rear; if rear_mode == "open" or d.is_open: return false
	var p: Vector3 = d.middle(); Snd.at("locked", p, -2.0); Game.make_noise(p, 6.0, "door")
	if rear_mode == "held": Game.toast.emit("It turns a little, and then it turns back."); once("n215"); return true
	if Game.player.global_position.z < -4.2: Game.toast.emit("Bolted, top and bottom. From the inside."); return true
	rear_mode = "open"; Snd.at("unlock", p, -2.0, 16.0, 0.8); Game.toast.emit("You draw the bolts."); return true
func unbolt() -> void: doors.crawl.lock = ""   # the low door out under the porch
# ---- props
func act_on(b: CollisionObject3D, prompt, cb) -> void:
	b.collision_layer |= 2; b.set_meta("prompt", prompt); b.set_meta("act", cb)
func prop(n: String, pos: Vector3, yaw := 0.0, o := {}) -> Node3D:
	var path := "res://assets/props/%s.glb" % n; var sc = load(path); if sc == null: return null
	var v: Node3D = sc.instantiate(); var d: Array = dims.get(n, [0.4, 0.4, 0.4, 0]); var k: float = o.get("s", 1.0); var sz := Vector3(d[0], d[1], d[2]) * k; var big := maxf(sz.x, maxf(sz.y, sz.z)); var b: CollisionObject3D; var is_loose: bool = o.get("loose", big < 0.62 and not o.has("act") and not o.has("fix"))
	if is_loose:
		var r := RigidBody3D.new(); r.mass = clampf(sz.x * sz.y * sz.z * 220.0, 0.25, 14.0); r.freeze = true; r.contact_monitor = true; r.max_contacts_reported = 2; r.continuous_cd = true; r.angular_damp = 1.5; r.body_entered.connect(_hit.bind(r)); r.set_meta("metal", o.get("metal", n.contains("metal") or n.contains("pot") or n.contains("pan") or n.contains("can") or n.contains("bucket") or n.contains("wrench"))); loose.append(r); b = r; b.collision_layer = 4 | 2; b.collision_mask = 1 | 4; b.set_meta("prompt", "Pick up"); b.set_meta("grab", true)
	else:
		b = AnimatableBody3D.new() if o.has("move") else StaticBody3D.new(); b.collision_layer = 1; if o.has("move"): b.sync_to_physics = false
	(o.par if o.has("par") else self).add_child(b); b.position = pos; b.rotation_degrees = Vector3(o.get("pitch", 0.0), yaw, o.get("roll", 0.0)); b.add_child(v); v.scale = Vector3.ONE * k; b.name = n
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(maxf(sz.x, 0.03), maxf(sz.y, 0.03), maxf(sz.z, 0.03)); c.shape = s; c.position.y = sz.y / 2; b.add_child(c)
	if is_loose: v.position.y = -sz.y / 2; c.position.y = 0; b.position.y += sz.y / 2 * cos(deg_to_rad(o.get("pitch", 0.0)))
	for m in v.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = clampf(big * 32.0, 14.0, 95.0); m.visibility_range_end_margin = 1.0; tiny[m] = m.visibility_range_end
		if big < 0.55: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if o.get("par", self) == self or not is_loose: put_zone(v, zone_of(b.global_position + Vector3(0, 0.3, 0)))
	if o.has("act"): act_on(b, o.get("prompt", "Use"), o.act)
	elif not is_loose and not o.has("dead"): act_on(b, o.get("prompt", "Search" if n.contains("cabinet") or n.contains("drawer") or n.contains("shelf") or n.contains("Night") or n.contains("desk") else "Touch"), _touch.bind(b, n))
	return b
func _hit(_o: Node, r: RigidBody3D) -> void:
	var s := r.linear_velocity.length(); if s < 0.9 or r.get_meta("t", 0) > Time.get_ticks_msec(): return
	r.set_meta("t", Time.get_ticks_msec() + 180); var l := clampf(s / 5.0, 0.15, 1.0)
	Snd.at(("drop_metal_%d" % (randi() % 2)) if r.get_meta("metal") else ("drop_wood_%d" % (randi() % 3)), r.global_position, linear_to_db(l), 26.0, randf_range(0.85, 1.2)); Game.make_noise(r.global_position, 4.0 + 13.0 * l, "drop")
var searched := {}
var tiny := {}           # props and how far away each stays visible
func _touch(b: Node3D, n: String) -> void:
	if n.contains("cabinet") or n.contains("drawer") or n.contains("Night") or n.contains("desk") or n.contains("shel"):
		Snd.at("drawer", b.global_position + Vector3.UP * 0.6, -4.0); Game.make_noise(b.global_position, 3.5, "drawer")
		if not searched.has(b):
			searched[b] = 1; seed(hash(b.global_position)); var hit := randf() < 0.42; randomize()
			if hit: await get_tree().create_timer(0.5).timeout; Game.give("battery")
			else: Game.toast.emit(["Dust.", "Receipts, back to 1998.", "Dead flies.", "Hearing aid batteries. Dozens.", "Nothing.", "A list of dates, no years."].pick_random())
		else: Game.toast.emit("Empty.")
	elif n.contains("hair") or n.contains("stool") or n.contains("ofa"): Snd.at("chair", b.global_position, -5.0, 16.0, randf_range(0.85, 1.1)); Game.make_noise(b.global_position, 6.0, "chair"); create_tween().tween_property(b, "rotation_degrees:y", b.rotation_degrees.y + (randf_range(-14, 14) if b is AnimatableBody3D else 0.0), 0.4)
	elif n.contains("bed"): Snd.at("cloth", b.global_position, -2.0); Game.toast.emit("Made. Tight corners. He never made a bed in his life.")
	else: Snd.at("cloth" if randf() < 0.5 else "pickup", b.global_position, -4.0)
func boxm(size: Vector3, pos: Vector3, mat: Material, par: Node3D = self, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = size; m.mesh = b; m.material_override = mat; par.add_child(m); m.position = pos; m.rotation_degrees = rot; m.visibility_range_end = clampf(maxf(size.x, maxf(size.y, size.z)) * 55.0, 7.0, 70.0); return m
func fabric(t: String, col: Color, sc := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_texture = Mats.tex(t + "_d.jpg"); m.normal_enabled = true; m.normal_texture = Mats.tex(t + "_n.jpg"); m.albedo_color = col; m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_scale = Vector3.ONE * sc; m.roughness = 0.95; return m
func bed(p: Vector3, yaw: float, col: Color, w := 1.0) -> void:
	var f := prop("old_bed_frame", p, yaw, {"prompt": "Look under", "act": func(): Game.player.peek_under(p)}); var q := fabric("knitted_fleece", col, 1.6); var s := fabric("rough_linen", Color("b8b2a2"), 1.0) if Mats.tex("rough_linen_d.jpg") else Mats.plain(Color("aaa595"), 1.0)
	boxm(Vector3(0.84 * w, 0.18, 1.84), Vector3(0, 0.52, 0), s, f); boxm(Vector3(0.90 * w, 0.09, 1.35), Vector3(0, 0.62, 0.24), q, f); boxm(Vector3(0.60 * w, 0.12, 0.34), Vector3(0, 0.66, -0.70), s, f, Vector3(-9, 2, 0))
func hide_spot(n: String, body: CollisionObject3D, eye: Vector3, look: float, out: Vector3) -> void: hides.append([n, eye]); act_on(body, "Hide", func(): Game.player.hide_in(eye, look, out))
func note(pos: Vector3, rot: Vector3, title: String, text: String, flag := "", size := Vector2(0.21, 0.28), par: Node3D = self) -> StaticBody3D:
	var b := StaticBody3D.new(); par.add_child(b); b.position = pos; b.rotation_degrees = rot; b.collision_layer = 2; var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = size; m.mesh = q; var mt := Mats.plain(Color("b9ae90"), 0.95); mt.albedo_texture = Mats.tex("beige_wall_001_d.jpg"); mt.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = mt; b.add_child(m)
	var l := Label3D.new(); l.text = title; l.font = load("res://assets/fonts/hand.ttf") if ResourceLoader.exists("res://assets/fonts/hand.ttf") else null; l.font_size = 40; l.pixel_size = size.x / 420.0; l.modulate = Color("1c1a18"); l.outline_size = 0; l.position = Vector3(0, size.y * 0.32, 0.002); l.double_sided = false; l.width = 380; l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.shaded = true; b.add_child(l)
	for i in 7: boxm(Vector3(size.x * randf_range(0.5, 0.78), 0.0025, 0.0005), Vector3(-size.x * 0.06, size.y * (0.16 - i * 0.075), 0.001), Mats.plain(Color("3a3632")), b)
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(size.x, size.y, 0.03); c.shape = s; b.add_child(c); b.set_meta("prompt", "Read"); b.set_meta("act", func(): Snd.ui("paper", -6.0); if Game.hud: Game.hud.read(title, text); if flag != "": Game.set_flag(flag)); return b
func _furnish() -> void:
	var G := HOUSE_Y; var U := UP; var C := CEL
	# front room
	var sofa := prop("Sofa_01", Vector3(-3.55, G, 3.35), 180); prop("ArmChair_01", Vector3(-4.35, G, 0.98), 48); things.rocker = prop("Rockingchair_01", Vector3(-2.75, G, 1.75), -118, {"move": 1, "prompt": "Touch", "act": func(): rock(2.0)}); prop("side_table_01", Vector3(-2.42, G, 0.36), 0, {"fix": 1})
	things.tv = prop("Television_01", Vector3(-2.42, G + 0.55, 0.36), 0, {"prompt": "Television", "act": func(): toggle_tv()}); prop("mantel_clock_01", Vector3(-3.85, G + 1.25, 0.34), 0); prop("standing_picture_frame_01", Vector3(-4.35, G + 1.25, 0.34), 80); prop("wooden_bookshelf_worn", Vector3(-4.88, G, 3.32), 90); prop("vintage_oil_lamp", Vector3(-5.12, G + 0.79, 1.62), 0, {"fix": 1, "s": 0.6}); prop("book_encyclopedia_set_01", Vector3(-3.3, G + 1.25, 0.34), 4, {"s": 0.8})
	rug(Vector3(-3.55, G + 0.006, 1.7), Vector2(2.75, 1.85), "oriental_rug"); _parlor(G, sofa)
	# Walter's room
	bed(Vector3(-4.7, G, -1.2), 0, Color("6d5a4a")); prop("metal_office_desk", Vector3(-3.75, G, -3.36), 0); prop("desk_lamp_arm_01", Vector3(-4.45, G + 0.79, -3.5), 30, {"fix": 1, "s": 0.7}); prop("binder_notebook", Vector3(-3.7, G + 0.79, -3.3), 12); prop("retro_multimeter", Vector3(-3.15, G + 0.79, -3.4), -20); prop("painted_wooden_chair_01", Vector3(-3.7, G, -2.6), 170, {"move": 1}); prop("drawer_cabinet", Vector3(-4.93, G, -3.0), 90, {"s": 0.6}); rug(Vector3(-3.4, G + 0.006, -1.2), Vector2(1.2, 1.9))
	things.clock = prop("vintage_grandfather_clock_01", Vector3(-2.32, G, -1.15), -90, {"prompt": "Open the clock", "act": func(): clock_open()}); things.clock_tick = Snd.loop_at("clock", things.clock, 2.0, 9.0)
	note(Vector3(-2.069, G + 1.5, -0.62), Vector3(0, -90, 1.5), "Doctor", "Hearing test, October.\n\nBoth ears far above normal for his age. I have never seen a chart like it.\n\nHe says he does not sleep because he can hear the refrigerator.\n\nHe asked me if I could do something to make it worse.", "")
	# hall
	prop("side_table_01", Vector3(-0.1, G, 1.55), -90, {"fix": 1, "dead": 1}); things.torch = prop("flashlight", Vector3(-0.1, G + 0.55, 1.42), 70, {"prompt": "Take the flashlight", "act": func(): Game.set_flag("got_light")}); steel(things.torch); things.answer = prop("cassette_player", Vector3(-0.1, G + 0.60, 1.74), -90, {"prompt": "Play messages", "act": func(): Game.set_flag("messages"), "pitch": -90.0}); things.answer_led = led(Vector3(-0.2, G + 0.62, 1.70)); prop("rubber_boots", Vector3(-0.25, G, 3.6), 200, {"dead": 1}); prop("ornate_mirror_01", Vector3(-1.94, G + 1.2, -3.55), 90, {"fix": 1, "prompt": "Look", "act": func(): mirror()})
	_photo(Vector3(0.132, G + 1.52, 0.35))
	# kitchen
	prop("electric_stove", Vector3(2.65, G, -3.55), 0, {"prompt": "Stove", "act": func(): Snd.at("switch", Vector3(2.65, 1.3, -3.4), -2.0); Game.toast.emit("Clicks. Nothing lights.")}); things.sink = prop("sink", Vector3(1.6, G + 0.67, -3.56), 0, {"prompt": "Tap", "act": func(): tap()}); things.fridge = prop("fridge", Vector3(4.78, G, 0.55), -90, {"prompt": "Refrigerator", "act": func(): once("f02")})
	prop("dining_table", Vector3(2.55, G, -0.75), 0, {"dead": 1, "s": 0.86}); for q in [[1.7, -1.75, 5], [3.3, -1.72, -8], [1.75, 0.3, 176], [3.45, 0.42, 205]]: prop("painted_wooden_chair_01", Vector3(q[0], G, q[1]), q[2], {"move": 1})
	prop("painted_wooden_cabinet_02", Vector3(0.64, G, 0.55), 90, {"s": 0.92}); things.fusebox = prop("power_box_01", Vector3(5.02, G + 1.2, -1.32), -90, {"prompt": "Fuse box", "act": func(): Game.set_flag("fusebox") if not Game.has("fuse") else Game.set_flag("fuse_in"), "s": 0.8}); prop("wall_clock", Vector3(0.29, G + 1.85, -1.3), 90, {"prompt": "Clock", "act": func(): Game.toast.emit("Stopped. 3:51."), "fix": 1})
	prop("pot_enamel_01", Vector3(2.72, G + 0.87, -3.6), 40); prop("brass_pan_01", Vector3(1.0, G + 0.93, -3.5), 100); prop("wicker_basket_01", Vector3(3.6, G + 0.93, -3.55), 10); things.player1 = prop("portable_cassette_player", Vector3(2.3, G + 0.757, -0.6), 15, {"prompt": "Tape player", "act": func(): Game.set_flag("play_tape1"), "s": 1.3}); prop("brass_pot", Vector3.ZERO) if false else null; prop("watering_can_metal_01", Vector3(4.6, G + 0.93, -3.5), 60); prop("jars", Vector3(4.95, G + 0.92, -2.3), 0)
	# pantry, somewhere to hide
	hide_spot("pantry", box_body(Vector3(1.0, G + 1.0, 3.55), Vector3(1.3, 2.0, 0.3)), Vector3(0.95, G + 1.42, 3.3), 90.0, Vector3(-0.5, G, 3.0)); shelf(Vector3(1.0, G, 3.74), 0, 0.09, true); prop("wooden_crate_01", Vector3(1.4, G, 1.7), 90); prop("metal_jerrycan", Vector3(0.55, G, 1.6), 20, {"loose": true}); prop("wooden_broom", Vector3.ZERO) if false else null
	# Nell's room
	bed(Vector3(-4.7, U, 1.3), 0, Color("4f6170")); things.alarm = prop("alarm_clock_01", Vector3(-4.95, U + 0.7, 2.75), 90, {"prompt": "Take the alarm clock", "act": func(): take_clock()}); prop("ClassicNightstand_01", Vector3(-4.92, U, 2.75), 90); var w1 := prop("vintage_cabinet_01", Vector3(-2.42, U, 1.35), -90, {"s": 0.88}); hide_spot("wardrobe", w1, Vector3(-2.35, U + 1.45, 1.35), 90.0, Vector3(-3.4, U, 1.35)); prop("vintage_suitcase", Vector3(-3.5, U, 3.6), 5); rug(Vector3(-3.6, U + 0.006, 2.0), Vector2(1.6, 1.6)); prop("wooden_stool_01", Vector3(-3.0, U, 3.5), 0, {"move": 1})
	# their room
	bed(Vector3(-4.55, U, -1.2), 0, Color("7a4a48"), 1.05); prop("ClassicNightstand_01", Vector3(-3.72, U, -0.35), 180); var w2 := prop("vintage_cabinet_01", Vector3(-3.2, U, -3.52), 0, {"s": 0.88}); hide_spot("their wardrobe", w2, Vector3(-3.2, U + 1.45, -3.5), 0.0, Vector3(-3.2, U, -2.5)); prop("standing_picture_frame_01", Vector3(-3.72, U + 0.7, -0.4), 200)
	# the sewing room
	things.sew = prop("dining_table", Vector3(3.9, U, -3.2), 0, {"s": 0.62, "prompt": "Her sewing", "act": func(): once("f03")}); prop("painted_wooden_chair_02", Vector3(4.6, U, 0.55), 135, {"move": 1}); prop("wheelchair_01", Vector3(1.0, U, -1.75), 40); prop("wooden_bookshelf_worn", Vector3(4.93, U, -0.6), -90, {"s": 0.9}); prop("fancy_picture_frame_02", Vector3(1.6, U + 1.2, -1.09), 180, {"prompt": "Straighten", "act": func(): Snd.at("scrape_0", Vector3(1.6, U + 1.5, -1.1), -12.0)})
	prop("bathtub", Vector3(1.95, U, 0.45), 90, {"prompt": "Bath", "act": func(): Game.toast.emit("Dry. Lined with blankets, like somebody slept in it."); Snd.at("cloth", Vector3(1.9, U + 0.4, 0.4))}); prop("ornate_mirror_01", Vector3(0.9, U + 1.2, 1.0), 180, {"prompt": "Look", "act": func(): mirror()}); prop("wooden_bucket_01", Vector3(0.6, U, 0.95), 0)
	hide_spot("upstairs closet", box_body(Vector3(1.0, U + 1.0, 3.6), Vector3(1.3, 2.0, 0.4)), Vector3(0.95, U + 1.42, 3.35), 90.0, Vector3(-0.5, U, 3.0)); prop("painted_wooden_chair_01", Vector3(-0.35, U, -3.5), 0, {"move": 1})
	# cellar
	shelf(Vector3(-4.1, C, -3.55), 0, 0.09, true); shelf(Vector3(-2.9, C, -3.55), 0, 0.09, true); shelf(Vector3(-4.85, C, -1.2), 90, 0.09, true); prop("washer", Vector3(-4.7, C, 3.25), 0, {"prompt": "Open the lid", "act": func(): Snd.at("drop_metal_1", Vector3(-4.7, C + 1, 3.2), -6.0); Game.toast.emit("One bedsheet, still pegged at the corners.")}); prop("Barrel_01", Vector3(-3.3, C, 3.2), 10); prop("wooden_barrels_01", Vector3.ZERO) if false else null; prop("old_tyre", Vector3(-0.35, C, 3.4), 0, {"loose": false, "pitch": -72.0}); prop("wooden_crate_01", Vector3(-3.6, C, 0.3), 95, {"loose": false}); prop("street_rat", Vector3(-3.6, C, 1.4), 40, {"act": func(): Snd.at("turkey_putt", Vector3(-3.6, C, 1.4), -10.0, 8.0, 2.2)})
	var rt := prop("root_cluster_01", Vector3(-4.6, C - 0.2, 0.9), 200, {"s": 0.55, "prompt": "Roots", "act": func(): Game.toast.emit("Cottonwood roots, through three feet of stone. They're warm.")}); things.roots = rt
	var dk := prop("metal_office_desk", Vector3(3.4, C, -3.3), 0, {"dead": 1}); hide_spot("under the desk", dk, Vector3(3.4, C + 0.55, -3.35), 0.0, Vector3(3.4, C, -2.2)); things.receiver = prop("receiver", Vector3(3.75, C + 0.79, -3.5), 0, {"prompt": "Receiver", "act": func(): Game.set_flag("receiver")}); things.nagra = prop("nagra", Vector3(3.02, C + 0.79, -3.35), 8, {"prompt": "Tape recorder", "act": func(): Game.set_flag("play_tape2")}); prop("binder_notebook", Vector3(3.35, C + 0.79, -3.05), -6)
	prop("metal_office_desk", Vector3(4.65, C, -0.35), -90, {"dead": 1, "s": 0.8}); things.phone = prop("phone", Vector3(4.6, C + 0.632, -0.2), -90, {"prompt": "Answer", "act": func(): Game.set_flag("phone_up"), "s": 0.95}); prop("vintage_radio_transceiver", Vector3(4.7, C + 0.632, -0.75), -90, {"fix": 1}); things.nagra2 = prop("portable_cassette_player", Vector3(4.45, C + 0.632, 0.15), -80, {"prompt": "A tape marked November 8", "act": func(): Game.set_flag("play_tape3"), "s": 1.3})
	prop("painted_wooden_chair_02", Vector3(3.2, C, -2.35), 185, {"move": 1}); shelf(Vector3(0.64, C, -0.15), 90, 0.09, true); shelf(Vector3(0.64, C, -1.3), 90, 0.09, true); prop("portable_generator", Vector3(7.2, YP, 2.3), 24); prop("wooden_stool_01", Vector3(2.2, C, 0.3), 0, {"move": 1}); prop("metal_jerrycan", Vector3(6.5, YP, 1.9), 40, {"loose": true}); prop("rusted_spade_01", Vector3(8.2, YP, 1.55), 0, {"pitch": -9.0}); prop("old_tyre", Vector3(5.6, YP, 1.75), 0, {"loose": false}); prop("wooden_crate_01", Vector3(2.9, YP, 1.9), 12, {"loose": false})
	for i in 3: hang(Vector3(0.95 + i * 1.12, C + 2.2, 0.93 + 0.03 * sin(i * 2.0)))
	note(Vector3(1.55, C + 1.35, -3.835), Vector3(0, 0, -1), "Tally", "1.  Ruth\n2.  Hunter, orange vest\n3.  Man from the gas company\n4.  Lady who reads the meter\n5.  Hunter's brother, came looking\n6.  Boy with the headphones\n7.  Surveyor\n8.  Surveyor's wife\n9.  Preacher\n10. Man who sold the photographs\n11. Deputy\n\n12. Me.", "tally", Vector2(0.44, 0.58))
	note(Vector3(2.25, C + 1.45, -3.835), Vector3(0, 0, 2), "Aiming", "BOTH dishes at the tree.\n\nNot the sky. It isn't in the sky any more.\n\nThe crank is on the end wall of the barn loft. Take it by moonlight. NO LAMP.\n\nTurn them when the wind is up.", "aim", Vector2(0.3, 0.4))
	note(Vector3(5.128, C + 1.4, -1.6), Vector3(0, -90, 0), "Noise floor", "Quietest rooms I have measured:\n\nThe station, chamber 2:  -9 dB\nThis cellar, 3 a.m.:  -12 dB\nUnder the tree:  the needle goes to the pin and stays there.\n\nThat's not quiet. Quiet has a bottom.\n\nThat's something holding its breath.", "")
	# the back room: her rug, his cabinet, the cat
	rug(Vector3(7.05, G + 0.008, -0.9), Vector2(2.9, 1.95), "medallion_rug"); prop("black_cabinet", Vector3(7.95, G, -3.62), 0, {"prompt": "Metal cabinet", "act": func(): Snd.at("drop_metal_1", Vector3(7.95, G + 1, -3.5), -9.0); Game.make_noise(Vector3(7.95, G + 1, -3.5), 6.0, "drawer"); Game.toast.emit("Locked. Somebody has taped cloth over every vent.")}); things.toy = prop("cat_toy", Vector3(6.75, G + 0.01, -0.55), 24); prop("ArmChair_01", Vector3(8.0, G, 0.42), -128); prop("side_table_01", Vector3(8.28, G, -0.95), -90, {"fix": 1}); prop("desk_lamp_arm_01", Vector3(8.28, G + 0.55, -0.95), -60, {"fix": 1, "s": 0.6}); prop("wicker_basket_01", Vector3(6.0, G, -3.5), 20); prop("wooden_bookshelf_worn", Vector3(6.75, G, -3.68), 0, {"s": 0.9}); prop("painted_wooden_cabinet_02", Vector3(5.95, G, 0.86), 180, {"s": 0.8})
	note(Vector3(6.35, G + 1.42, -3.868), Vector3(0, 0, -1.5), "The cat", "Feed her at six. She will tell you.\n\nShe always knows first. If she stops what she is doing and looks at a wall, look at which wall.\n\nIf she leaves the room, leave the room.\n\nShe will bring back anything you throw. Don't throw it where you can't see.", "cat_note")
	cat = load("res://scripts/cat.gd").new(); add_child(cat); cat.setup(Vector3(6.55, G + 0.01, -0.95), 38.0, "crouch"); put_zone(cat, "ground"); cat2 = load("res://scripts/cat.gd").new(); add_child(cat2)
	cat2.setup(things.cottage.transform * Vector3(6.84, 1.035, 1.93), lay.cottage.yaw, "sit")
	# the spare room upstairs
	prop("vintage_suitcase", Vector3(8.0, U, 0.6), 80); prop("wooden_crate_01", Vector3(6.2, U, -3.4), 8, {"loose": false}); prop("vintage_cabinet_01", Vector3(8.18, U, -2.3), -90, {"s": 0.88}); prop("painted_wooden_chair_02", Vector3(7.0, U, 0.1), 176, {"move": 1}); prop("standing_picture_frame_01", Vector3(6.2, U + 0.45, -3.4), 20)
	note(Vector3(7.4, U + 1.4, 1.063), Vector3(0, 180, 1), "Window seat", "From this chair, at night, in order:\n\nthe dishes\nthe gap in the hedge\nthe field\n\nCount what is standing in the gap.\n\nIt should be nothing.", "")
	prop("twig_wreath", Vector3(8.545, G + 1.55, 2.9), -90, {"fix": 1, "prompt": "Wreath", "act": func(): Snd.at("cloth", Vector3(8.5, G + 1.8, 2.9), -8.0); Game.toast.emit("Black twigs, wired tight. There is hair in it.")})
	# shed
	var S := Node3D.new(); add_child(S); S.transform = shed_x; var Y := 0.08
	prop("tool_cart", Vector3(2.6, Y, -1.5), 0, {"par": S, "s": 0.85}); prop("metal_toolbox", Vector3(1.9, Y, 1.75), 180, {"par": S, "fix": 1, "prompt": "Search the toolbox", "act": func(): Game.set_flag("toolbox")}); prop("wooden_crate_01", Vector3(3.0, Y, 1.5), 90, {"par": S, "loose": false}); prop("old_drill_press", Vector3(0.4, Y, -1.7), 0, {"par": S}); prop("rusted_spade_01", Vector3(3.35, Y, 0.2), -90, {"par": S, "pitch": -8.0}); prop("metal_jerrycan", Vector3(0.3, Y, 1.7), 10, {"par": S}); prop("bolt_cutters_01", Vector3(1.0, Y, 2.05), 0, {"par": S, "pitch": -10.0})
	prop("mower", Vector3(-2.62, Y, 0.45), -84, {"par": S, "prompt": "Mower", "act": func(): Snd.at("drop_metal_0", S.global_position, -10.0, 14.0, 0.8); Game.toast.emit("Out of gas. The key is in it.")}); prop("bicycle", Vector3(-1.9, Y, -1.72), 90, {"par": S, "roll": 0.0, "prompt": "Bicycle", "act": func(): Snd.at("chain", S.global_position, -10.0, 14.0, 1.3); Game.toast.emit("Your old route was forty minutes. He used to time you.")}); prop("bin_bags", Vector3(-2.95, Y, 1.86), 170, {"par": S, "prompt": "Bags", "act": func(): Snd.at("cloth", S.global_position, -4.0); Game.toast.emit("Foam, egg boxes, carpet. Everything soft he could find.")}); prop("wooden_crate_01", Vector3(-3.1, Y, -1.0), 15, {"par": S, "loose": false}); prop("old_tyre", Vector3(-0.75, Y, -0.9), 0, {"par": S, "loose": false}); prop("watering_can_metal_01", Vector3(-3.0, Y, 1.5), 30, {"par": S}); things.gnome = prop("garden_gnome", Vector3(-3.15, Y, -1.6), 40, {"par": S, "s": 0.7, "prompt": "Gnome", "act": func(): gnome()})
	# barn
	var B := Node3D.new(); add_child(B); B.transform = barn_x; var F := 2.75; things.B = B
	for q in [[-9.9, 2.9, 0], [-9.9, 1.4, 4], [-8.4, 2.9, -3], [-8.5, 4.8, 2], [-10.0, 4.8, 90], [-9.9, -1.6, 0], [4.5, -4.9, 0], [6.1, -4.9, 3], [7.7, -4.9, -2], [9.3, -4.9, 0], [5.5, 5.2, 2, 0.8], [7.1, 5.15, 0, 0.8], [8.8, 5.2, -4, 0.8], [3.2, 5.1, 88]]:
		for l in (3 if absi(int(q[0] * 7)) % 2 == 0 else 2): prop("hay_square", Vector3(q[0] + 0.05 * l, F + l * 0.49 + (q[3] if q.size() > 3 else 0.0), q[1]), 90.0 + q[2] + l * 2.0, {"par": B, "dead": 1} if l > 0 else {"par": B})
	prop("wooden_ladder", Vector3(-3.4, F, 5.2), 0, {"par": B, "s": 1.5}); prop("wooden_barrels_01", Vector3.ZERO) if false else null; prop("Barrel_01", Vector3(9.8, F, 2.0), 0, {"par": B}); prop("wooden_crate_01", Vector3(8.6, F, 1.9), 40, {"par": B, "loose": false}); prop("wooden_bucket_01", Vector3(2.0, F, 1.0), 0, {"par": B, "pitch": 0.0}); prop("pot_enamel_01", Vector3(4.6, F, -1.1), 0, {"par": B}); prop("wooden_bucket_01", Vector3(6.4, F, 0.9), 0, {"par": B}); prop("Lantern_01", Vector3(-5.6, F, -4.6), 0, {"par": B})
	things.crank = _crank(); B.add_child(things.crank); things.crank.position = Vector3(10.62, F + 1.42, 0); act_on(things.crank, "Take the crank", func(): Game.set_flag("crank"))
	for x in [-9.0, -6.2, -3.4]: prop("hay_square", Vector3(x, 0.06, -4.2), 8 * x, {"par": B, "dead": 1})
	prop("wooden_bucket_01", Vector3(-7.6, 0.05, 2.6), 0, {"par": B}); prop("rusted_spade_01", Vector3(-9.9, 0.05, 3.9), 0, {"par": B, "pitch": -8.0}); prop("street_rat", Vector3(-4.0, 0.05, 2.0), 0, {"par": B, "act": func(): pass}); things.barn_tape = prop("portable_cassette_player", Vector3(-4.9, 0.95, -5.6), 180, {"par": B, "prompt": "Tape player", "act": func(): Game.set_flag("play_t41"), "s": 1.3})
	# moonlight through the boards
	things.shafts = []; var sm := ShaderMaterial.new(); sm.shader = Shader.new(); sm.shader.code = "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled; uniform vec3 col : source_color = vec3(0.3,0.38,0.5); uniform float amt = 0.2; void fragment(){ float e=smoothstep(0.0,0.5,UV.x)*smoothstep(1.0,0.5,UV.x); ALBEDO=col*amt*e*(1.0-UV.y)*(1.0-UV.y)*smoothstep(0.0,0.08,UV.y); }"; things.shaft_m = sm
	for q in [[-7.5, 0.5], [-4.2, 0.35], [-0.6, 0.6], [2.2, 0.3], [5.0, 0.55], [8.6, 0.4], [9.9, 0.25]]:
		for k in 2: var ql := MeshInstance3D.new(); var qm := PlaneMesh.new(); qm.size = Vector2(q[1], 8.0); qm.orientation = PlaneMesh.FACE_Z; ql.mesh = qm; ql.material_override = sm; B.add_child(ql); ql.position = Vector3(q[0], F + 2.4, 3.3); ql.rotation_degrees = Vector3(-52, 0, 0) if k == 0 else Vector3(-52, 90, 0); ql.rotation_degrees = Vector3(-52, 0, 0); ql.rotate_object_local(Vector3.UP, k * PI / 2); put_zone(ql, "loft")
	for x in [-7.0, -0.5, 6.5]: var o := OmniLight3D.new(); o.light_color = Color(0.55, 0.68, 0.95); o.light_energy = 1.5; o.omni_range = 11.0; o.omni_attenuation = 0.8; o.light_specular = 0.2; B.add_child(o); o.position = Vector3(x, F + 2.6, 2.2); put_zone(o, "loft")
	var bar := boxm(Vector3(3.6, 0.14, 0.09), Vector3(0, F + 1.2, -6.28), Mats.surface("beam"), B); things.bar = bar; var bb := StaticBody3D.new(); bar.add_child(bb); var bc := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(3.6, 0.5, 0.2); bc.shape = bs; bb.add_child(bc); bb.collision_layer = 2; act_on(bb, "Lift the bar", func(): lift_bar())
## The front room the way it is: sage walls, pine floor, a turned lamp, orange pillows, a long dark console.
func _parlor(G: float, sofa: Node3D) -> void:
	var fl := prop("floor_lamp", Vector3(-2.36, G, 2.36), 0, {"prompt": "Lamp", "act": func(): flip("living")}); for m in fl.find_children("*", "MeshInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in m.mesh.get_surface_count(): if m.mesh.surface_get_material(i) and m.mesh.surface_get_material(i).resource_name == "lamp_shade": var sm := StandardMaterial3D.new(); sm.albedo_color = Color("d6be8e"); sm.roughness = 0.9; sm.cull_mode = BaseMaterial3D.CULL_DISABLED; m.set_surface_override_material(i, sm); things.shade = sm
	for q in [[-2.98, 3.56, 18.0, -14.0], [-3.22, 3.62, -6.0, -8.0], [-4.12, 3.6, 190.0, 10.0]]: prop("pillow", Vector3(q[0], G + 0.40, q[1]), 180.0 + q[2], {"s": 0.82, "roll": q[3], "pitch": 12.0, "loose": false, "dead": 1})
	for m in sofa.find_children("*", "MeshInstance3D", true, false):   # hers was burgundy
		for i in m.mesh.get_surface_count(): var om: Material = m.mesh.surface_get_material(i); if om is StandardMaterial3D: var nm: StandardMaterial3D = om.duplicate(); nm.albedo_color = Color(1.0, 0.36, 0.36); m.set_surface_override_material(i, nm)
	var dk := Mats.plain(Color("17120f"), 0.55); var top := Mats.surface("red_marble"); var K := Node3D.new(); add_child(K); K.position = Vector3(-5.13, G, 2.15); put_zone(K, "ground")
	boxm(Vector3(0.42, 0.035, 1.55), Vector3(0, 0.77, 0), top, K); boxm(Vector3(0.39, 0.16, 1.48), Vector3(0, 0.67, 0), dk, K); for y in [0.14, 0.40]: boxm(Vector3(0.38, 0.03, 1.46), Vector3(0, y, 0), dk, K)
	for x in [-0.175, 0.175]: for z in [-0.72, 0.72]: boxm(Vector3(0.045, 0.76, 0.045), Vector3(x, 0.38, z), dk, K)
	for z in [-0.36, 0.36]: boxm(Vector3(0.012, 0.11, 0.62), Vector3(0.198, 0.67, z), Mats.plain(Color("211a16"), 0.5), K); boxm(Vector3(0.02, 0.02, 0.05), Vector3(0.21, 0.67, z), Mats.surface("brass"), K)
	var kb := box_body(K.position + Vector3(0, 0.4, 0), Vector3(0.42, 0.8, 1.55)); kb.collision_layer = 3; act_on(kb, "Search", _touch.bind(kb, "drawer")); prop("standing_picture_frame_01", K.position + Vector3(0, 0.79, 0.52), 74); prop("standing_picture_frame_01", K.position + Vector3(0.02, 0.79, 0.24), 96, {"s": 0.8})
	for q in [[-0.05, 0.11, 0.07], [0.03, 0.15, 0.055], [-0.02, 0.09, 0.06]]: var c := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = q[2] * 0.5; cm.bottom_radius = q[2] * 0.52; cm.height = q[1]; c.mesh = cm; c.material_override = Mats.plain(Color("d9d0b6"), 0.6); K.add_child(c); c.position = Vector3(q[0], 0.79 + q[1] / 2, -0.12 - q[2] * 3.0 + q[0]); c.visibility_range_end = 20.0
	for q in [[0.0, -0.42, 0.13], [0.02, -0.08, 0.10], [-0.02, 0.32, 0.14]]: var c := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = q[2]; sp.height = q[2] * 1.5; c.mesh = sp; c.material_override = Mats.plain(Color("121a19"), 0.16); K.add_child(c); c.position = Vector3(q[0], 0.415 + q[2] * 0.7, q[1]); c.visibility_range_end = 20.0
	var card := boxm(Vector3(0.40, 0.52, 0.012), Vector3(-2.62, G + 1.16, 3.862), Mats.plain(Color("d8d6cc"), 0.8), self, Vector3(4, 180, -1.5)); put_zone(card, "ground"); for q in [["CAUTION", 0.10, 46], ["SPEAK QUIETLY", -0.05, 34], ["OR NOT AT ALL", -0.13, 34]]: var l := Label3D.new(); l.text = q[0]; l.font = load("res://assets/fonts/ui.ttf") if ResourceLoader.exists("res://assets/fonts/ui.ttf") else null; l.font_size = q[2]; l.pixel_size = 0.001; l.modulate = Color("23211e"); l.outline_size = 0; l.shaded = true; card.add_child(l); l.position = Vector3(0, q[1], 0.0075)
	var w := StandardMaterial3D.new(); w.albedo_texture = Mats.tex("serape_d.jpg"); w.roughness = 1.0; w.cull_mode = BaseMaterial3D.CULL_DISABLED; w.normal_enabled = true; w.normal_texture = Mats.tex("knitted_fleece_n.jpg"); var bl := prop("serape", Vector3(8.0, G, 0.42), -128, {"dead": 1}); for m in bl.find_children("*", "MeshInstance3D", true, false): m.material_override = w
func steel(n: Node) -> void:
	for m in n.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var k: String = m.mesh.surface_get_material(i).resource_name if m.mesh.surface_get_material(i) else ""
			var t: Material = {"torch_steel": Mats.plain(Color(0.33, 0.34, 0.35), 0.32, 0.85), "torch_grip": Mats.plain(Color(0.05, 0.05, 0.052), 0.55, 0.2), "torch_lens": Mats.plain(Color(0.7, 0.68, 0.6), 0.1, 0.4), "torch_red": Mats.plain(Color(0.45, 0.04, 0.03), 0.4)}.get(k); if t: m.set_surface_override_material(i, t)
func box_body(p: Vector3, s: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new(); add_child(b); b.position = p; b.collision_layer = 2; var c := CollisionShape3D.new(); var q := BoxShape3D.new(); q.size = s; c.shape = q; b.add_child(c); return b
func shelf(p: Vector3, yaw: float, s: float, jars := false) -> void:
	var b := prop("steel_frame_shelves_01", p, yaw, {"s": s, "prompt": "Search"}); if not jars: return
	for r in 3:
		for i in 3: if randf() < 0.72: prop(["jars", "jars", "pot_enamel_01", "wicker_basket_01", "book_encyclopedia_set_01"][(r * 3 + i + int(absf(p.x) * 3.0)) % 5], b.to_global(Vector3(-0.3 + i * 0.3, [0.17, 0.62, 1.07][r], 0.02)), yaw + randf_range(-25, 25), {"s": 0.8})
func hang(p: Vector3) -> void:   # blankets he hung to deaden the room
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(1.08, 1.75); q.orientation = PlaneMesh.FACE_Z; m.mesh = q; var f := fabric("hessian_230", Color("8a7c64"), 1.4); f.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = f; add_child(m); m.position = p - Vector3(0, 0.875, 0); m.rotation_degrees.y = randf_range(-5, 5)
func rug(p: Vector3, s: Vector2, tx := "") -> void:
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = s; m.mesh = q; var f := StandardMaterial3D.new(); f.albedo_texture = Mats.tex("dirty_carpet_d.jpg"); f.albedo_color = Color("7c5a50"); f.normal_enabled = true; f.normal_texture = Mats.tex("dirty_carpet_n.jpg"); f.roughness = 1.0; if tx != "": f.albedo_texture = Mats.tex(tx + "_d.jpg"); f.normal_texture = Mats.tex(tx + "_n.jpg"); f.albedo_color = Color("b3a995") if tx != "oriental_rug" else Color(1.7, 1.6, 1.45)
	m.material_override = f; add_child(m); m.position = p; m.rotation_degrees.y = randf_range(-3, 3)
func led(p: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.006; s.height = 0.012; m.mesh = s; m.material_override = Mats.glow(Color(1, 0.05, 0.02), 6.0); add_child(m); m.position = p; var t := m.create_tween().set_loops(); t.tween_callback(func(): m.visible = not m.visible).set_delay(0.55); return m
func _crank() -> StaticBody3D:
	var b := StaticBody3D.new(); var i := Mats.surface("iron"); var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(0.25, 0.6, 0.4); c.shape = s; b.add_child(c); boxm(Vector3(0.03, 0.42, 0.035), Vector3.ZERO, i, b); boxm(Vector3(0.16, 0.035, 0.035), Vector3(-0.08, 0.2, 0), i, b)
	var h := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.019; y.bottom_radius = 0.022; y.height = 0.15; h.mesh = y; h.rotation_degrees.z = 90; h.position = Vector3(0.07, -0.19, 0); h.material_override = Mats.surface("old_wood"); b.add_child(h); return b
# ---- the photograph
func _photo(p: Vector3) -> void:
	var b := StaticBody3D.new(); add_child(b); b.position = p; b.rotation_degrees.y = -90; b.collision_layer = 2; var W := 0.86; var HH := 0.66
	var wood := fabric("dark_wood", Color("6b2a22"), 2.0); for q in [[Vector3(W + 0.1, 0.055, 0.035), Vector3(0, HH / 2 + 0.025, 0)], [Vector3(W + 0.1, 0.055, 0.035), Vector3(0, -HH / 2 - 0.025, 0)], [Vector3(0.055, HH, 0.035), Vector3(W / 2 + 0.025, 0, 0)], [Vector3(0.055, HH, 0.035), Vector3(-W / 2 - 0.025, 0, 0)]]: boxm(q[0], q[1], wood, b)
	boxm(Vector3(W, HH, 0.008), Vector3(0, 0, -0.004), Mats.plain(Color("1f3a30"), 0.95), b); boxm(Vector3(W - 0.17, HH - 0.17, 0.003), Vector3(0, 0, 0.002), Mats.plain(Color("cfc9a6"), 0.9), b)
	photo_q = MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(W - 0.185, HH - 0.185); photo_q.mesh = qm; photo_q.position.z = 0.005; b.add_child(photo_q); var m := StandardMaterial3D.new(); m.roughness = 0.32; photo_q.material_override = m
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(W + 0.1, HH + 0.1, 0.06); c.shape = s; b.add_child(c); b.set_meta("prompt", "Look at the photograph"); b.set_meta("act", func(): look_photo()); things.photo = b
var photo_stage := 0
func set_photo(i: int) -> void:
	photo_stage = mini(i, ptex.size() - 1)
	if photo_stage >= 0: photo_q.material_override.albedo_texture = ptex[photo_stage]
func look_photo() -> void:
	Snd.ui("scrape_2", -18.0); if Game.hud: Game.hud.show_photo(ptex[photo_stage] if photo_stage < ptex.size() else null)
	Game.set_flag("photo_%d" % photo_stage)
# ---- things that work
func once(line: String) -> void:
	if Game.flag("said_" + line): return
	Game.flags["said_" + line] = true; Snd.say(line)
func rock(t: float) -> void:
	var r: Node3D = things.rocker; Snd.at("creak_1", r.global_position, -6.0, 14.0, 0.8); Game.make_noise(r.global_position, 4.0, "chair"); var tw := create_tween()
	for i in int(t * 3.0): tw.tween_property(r, "rotation_degrees:x", (9.0 if i % 2 == 0 else -9.0) * (1.0 - i / (t * 3.0)), 0.62).set_trans(Tween.TRANS_SINE)
	tw.tween_property(r, "rotation_degrees:x", 0.0, 0.5)
var tv_on := false
func toggle_tv(v = null) -> void:
	var on_: bool = (not tv_on) if v == null else v
	if on_ and not power: Game.toast.emit("Dead."); return
	tv_on = on_; Snd.at("switch", things.tv.global_position, -2.0)
	if not things.has("tv_snd"):
		things.tv_snd = Snd.loop_at("static", things.tv, 3.0, 14.0); var s := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.33, 0.27); s.mesh = q; s.position = Vector3(-0.075, 0.25, 0.235); things.tv.add_child(s); var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type spatial; render_mode unshaded; float r(vec2 p){return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5);} void fragment(){ vec2 g=floor(UV*vec2(150.0,110.0)); float n=r(g+fract(TIME)*97.0); float b=0.75+0.25*sin(UV.y*9.0-TIME*5.0); vec2 c=UV-0.5; ALBEDO=vec3(0.75,0.85,1.0)*n*b*1.6*smoothstep(0.52,0.36,max(abs(c.x),abs(c.y))); }"; s.material_override = m; things.tv_scr = s
		var l := OmniLight3D.new(); l.light_color = Color(0.6, 0.72, 1.0); l.omni_range = 4.5; l.light_energy = 1.1; l.position = Vector3(0, 0.3, 0.7); things.tv.add_child(l); things.tv_l = l
	things.tv_scr.visible = on_; things.tv_l.visible = on_; things.tv_snd.stream_paused = not on_
	if on_: once("f01") if Game.flag("tape1_done") else null
	else: Game.set_flag("tv_off")
var tap_p: GPUParticles3D
var tap_s: AudioStreamPlayer3D
func tap() -> void:
	if tap_s == null: tap_s = AudioStreamPlayer3D.new(); tap_s.stream = Snd._load("sfx/tap"); tap_s.unit_size = 3.0; tap_s.bus = "SFX"; things.sink.add_child(tap_s)
	if tap_s.playing: tap_s.stop(); Snd.at("switch", things.sink.global_position, -8.0)
	else: tap_s.play(); Game.make_noise(things.sink.global_position, 5.0, "tap"); Game.toast.emit("It runs brown, then clear.")
func mirror() -> void:
	Game.toast.emit(["You look like him when you're tired.", "Your breath fogs the glass. So does somebody else's, higher up."][1 if Snd.hush > 0.05 or Game.chapter > 1 and randf() < 0.4 else 0]); Snd.ui("breath_out", -18.0)
func gnome() -> void:
	Snd.at("pickup", things.gnome.global_position); Game.toast.emit("He's facing the wall. You're fairly sure he wasn't."); things.gnome.rotation_degrees.y += 180.0
func clock_open() -> void:
	if Game.flag("cellarkey"): return
	Game.set_flag("clock")
func take_clock() -> void: Game.give("clock"); things.alarm.queue_free(); Snd.ui("wind_key", -14.0)
func lift_bar() -> void:
	Snd.at("drop_wood_0", things.bar.global_position, 2.0, 30.0, 0.7); Game.make_noise(things.bar.global_position, 11.0, "bar"); things.bar.queue_free()
	for k in ["loftL", "loftR"]: doors[k].lock = ""; doors[k].toggle()
	Game.set_flag("bar")
func pull(n) -> void: if is_instance_valid(n): n.queue_free()
# ---- lamps
func _lamps() -> void:
	var G := HOUSE_Y; var L := {"living": [Vector3(-2.36, G + 1.19, 2.36), 8.0], "study": [Vector3(-3.6, G + 2.45, -2.0), 5.0], "hall": [Vector3(-0.5, G + 2.45, 1.2), 5.5], "kitchen": [Vector3(2.6, G + 2.3, -1.3), 6.5], "pantry": [Vector3(1.0, G + 2.4, 2.6), 3.0], "landing": [Vector3(-0.4, UP + 2.3, -2.4), 5.5], "nell": [Vector3(-3.6, UP + 2.3, 2.0), 5.0], "parents": [Vector3(-3.6, UP + 2.3, -2.0), 5.0], "sewing": [Vector3(3.4, UP + 2.3, -2.2), 5.5], "bath": [Vector3(1.4, UP + 2.3, 0.2), 3.5], "cellar": [Vector3(-2.9, CEL + 1.95, -1.0), 6.0], "listen": [Vector3(3.2, CEL + 1.95, -2.2), 5.5], "porch": [Vector3(-0.9, G + 2.56, 4.52), 8.0], "back": [Vector3(7.0, G + 2.4, -1.2), 6.0], "spare": [Vector3(7.0, UP + 2.3, -1.2), 5.0], "rear": [Vector3(-0.21, G + 2.42, -4.36), 8.5]}
	var sw := {"living": [Vector3(-2.07, G + 1.25, 2.62), -90], "study": [Vector3(-2.07, G + 1.25, -2.0), -90], "hall": [Vector3(-0.25, G + 1.25, 3.87), 180], "kitchen": [Vector3(0.27, G + 1.25, -1.86), 90], "nell": [Vector3(-2.07, UP + 1.25, 2.62), -90], "parents": [Vector3(-2.07, UP + 1.25, -2.0), -90], "sewing": [Vector3(0.27, UP + 1.25, -2.0), 90], "landing": [Vector3(0.13, UP + 1.25, -1.8), -90], "bath": [Vector3(0.27, UP + 1.25, 0.78), 90], "cellar": [Vector3(-1.45, G + 1.25, 2.36), 180], "listen": [Vector3(0.36, CEL + 1.2, -1.95), 90], "back": [Vector3(5.67, G + 1.25, 0.1), 90], "spare": [Vector3(5.67, UP + 1.25, -1.9), 90]}
	for k in L:
		var n := Node3D.new(); add_child(n); n.position = L[k][0]; var o := OmniLight3D.new(); o.light_color = Color(1.0, 0.72, 0.42); o.omni_range = L[k][1]; o.light_energy = 3.4 if k == "living" else (1.7 if not k in ["cellar", "listen"] else 1.15); o.omni_attenuation = 1.3; o.light_size = 0.04; n.add_child(o); o.visible = false; o.light_volumetric_fog_energy = 0.3
		var b := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.038; s.height = 0.085; b.mesh = s; b.material_override = Mats.plain(Color(0.8, 0.78, 0.7), 0.2); n.add_child(b); var cord := boxm(Vector3(0.012, 0.28, 0.012), Vector3(0, 0.18, 0), Mats.plain(Color("1a1714")), n); cord.visible = not k in ["living", "rear"]; lamps[k] = {"l": o, "b": b, "on": false, "e": o.light_energy, "n": n, "f": 0.0}
		if sw.has(k): var w := box_body(sw[k][0], Vector3(0.12, 0.16, 0.12)); w.rotation_degrees.y = sw[k][1]; boxm(Vector3(0.075, 0.115, 0.012), Vector3.ZERO, Mats.plain(Color("cfc8b0"), 0.4), w); boxm(Vector3(0.012, 0.026, 0.022), Vector3(0, 0, 0.008), Mats.plain(Color("e4dcc4"), 0.4), w); act_on(w, "Light switch", flip.bind(k))
func flip(k: String, v = null) -> void:
	var a: Dictionary = lamps[k]; a.on = (not a.on) if v == null else v; Snd.at("switch", a.n.global_position - Vector3(0, 1, 0), -5.0); if v == null: Game.make_noise(a.n.global_position, 2.0, "switch"); Game.set_flag("switch_tried")
	_lamp(k)
func _lamp(k: String) -> void:
	var a: Dictionary = lamps[k]; var v: bool = a.on and power; a.l.visible = v; a.b.material_override = Mats.glow(Color(1.0, 0.75, 0.45), 5.0) if v else Mats.plain(Color(0.8, 0.78, 0.7), 0.2)
	if k == "living" and things.has("shade"): things.shade.emission_enabled = v; things.shade.emission = Color(1.0, 0.62, 0.28); things.shade.emission_energy_multiplier = 0.7
func set_power(v: bool) -> void:
	power = v
	for k in lamps: _lamp(k)
	if v and not things.has("fr"): things.fr = Snd.loop_at("fridge", things.fridge, 2.0, 7.0)
	if things.has("fr"): things.fr.stream_paused = not v
	if not v and tv_on: toggle_tv(false)
func flicker(k: String, t := 0.6) -> void: lamps[k].f = t
# ---- the yard and what grows
func _plants() -> void:
	var g := _glb("plants"); var ms := {}
	for o in g.find_children("*", "MeshInstance3D", true, false):
		ms[o.name] = o.mesh
		for i in o.mesh.get_surface_count(): o.mesh.surface_set_material(i, Mats.surface(o.mesh.surface_get_material(i).resource_name) if o.mesh.surface_get_material(i).resource_name != "grass" else null)
	g.free(); things.pm = ms; var cells := {}; var body := StaticBody3D.new(); add_child(body)
	for t in lay.trees:
		var lo: bool = String(t[3]).ends_with("_lo"); var z := 48.0 if lo else (24.0 if ms.has(t[3] + "_lo") else 34.0); var k := "%s_%d_%d" % [t[3], floori(t[0] / z), floori(t[2] / z)]
		if not cells.has(k): cells[k] = [t[3], []]
		var tb2 := Basis(Vector3.UP, t[5]); if t.size() > 6: tb2 = Basis(Vector3(cos(t[5]), 0, sin(t[5])), t[6]) * tb2
		cells[k][1].append(Transform3D(tb2.scaled(Vector3.ONE * t[4]), Vector3(t[0], t[1], t[2])))
		if not lo: _trunk(body, Vector3(t[0], t[1], t[2]), {"cedar": 0.5, "beech": 0.07, "pole": 0.10, "stub_a": 0.22, "stub_b": 0.20, "dead": 0.27, "wood_b": 0.42, "wood_c": 0.25}.get(t[3], 0.32) * t[4])
	for k in cells:
		var n: String = cells[k][0]; var xs: Array = cells[k][1]
		if ms.has(n + "_lo"):
			var hi := multi(ms[n], xs, 44.0); hi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; trees_near.append(hi); var lw := multi(ms[n + "_lo"], xs, 260.0); lw.visibility_range_begin = 44.0; lw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; trees_far.append(lw)
			var sh := multi(ms[n + "_lo"], xs, 44.0); sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		else:
			var mi := multi(ms[n], xs, 260.0); trees_far.append(mi); if n.ends_with("_lo"): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			elif n in ["beech", "pole", "oak_a", "oak_b", "oak_c"]: soft.append(mi)
	var cc := {}
	for c in lay.corn:
		var k := "%d_%d_%d" % [int(absf(c[4]) * 10.0) % 3, floori(c[0] / 12.0), floori(c[2] / 12.0)]
		if not cc.has(k): cc[k] = []
		cc[k].append(Transform3D(Basis(Vector3.UP, c[4]).scaled(Vector3(1, c[3], 1)), Vector3(c[0], c[1], c[2])))
	for k in cc: corn.append(multi(ms["corn_" + k[0]], cc[k], 58.0)); soft.append(corn[-1])
	var ct: Array = lay.cottonwood; things.tree = Vector3(ct[0], ct[1] + 0.4, ct[2]); for n in ["cottonwood", "cotton_roots"]: multi(ms[n], [Transform3D(Basis(), Vector3(ct[0], ct[1], ct[2]))], 220.0)
	_trunk(body, things.tree, 1.35); var tb := box_body(things.tree + Vector3(0, 1.5, 0), Vector3(3.0, 3.0, 3.0)); act_on(tb, "Put your ear to it", func(): ear())
	var mp := at(35.8, 43.0); maple = multi(ms.maple, [Transform3D(Basis().scaled(Vector3.ONE * 1.05), mp)], 160.0); _trunk(body, mp, 0.25)
	var hb := StaticBody3D.new(); add_child(hb); var hx := []
	for h in lay.hedges:
		var a := Vector2(h[0], h[1]); var b := Vector2(h[2], h[3]); var n := int(a.distance_to(b) / 0.62) + 1
		for i in n + 1: var p := a.lerp(b, float(i) / n); hx.append(Transform3D(Basis(Vector3.UP, randf() * 6.0).scaled(Vector3(1.75, h[4], 1.75)), on(p.x, p.y, -0.05)))
		var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(a.distance_to(b) + 1.2, 2.2, 1.3); c.shape = s; var mid := (a + b) / 2; c.position = on(mid.x, mid.y, 0.8); c.rotation.y = -atan2(b.y - a.y, b.x - a.x); hb.add_child(c)
	for q in [[-2.75, 5.15, 0.85, 1.1], [-3.7, 4.95, 0.75, 1.0], [-4.7, 4.95, 0.7, 1.0]]: hx.append(Transform3D(Basis(Vector3.UP, q[0]).scaled(Vector3(q[3], q[2], q[3])), Vector3(q[0], Y0 - 0.05, q[1])))
	var bw := at(-0.5, 16.9, -0.1); for i in 14: var q := Vector3(sin(i * 2.4) * 1.75 * sqrt((i + 0.5) / 14.0), 0.0, cos(i * 2.4) * 0.8 * sqrt((i + 0.5) / 14.0)); hx.append(Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3(1.9, 1.75 - 0.75 * pow(q.length() / 1.9, 2.0), 1.9)), bw + q))   # the big round boxwood
	_shrubs(ms); _ivy(ms)
	soft.append(multi(ms.hedge, hx, 90.0))
	grass = load("res://scripts/grass.gd").new(); add_child(grass); grass.setup(self, ms)
## A glossy holly by the steps, the rose bush across from it, leaf mulch between.
func _treeline() -> void:   # the ridge of woods past the fields, all the way round
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 215.0; c.bottom_radius = 215.0; c.height = 34.0; c.radial_segments = 48; c.rings = 1; c.cap_top = false; c.cap_bottom = false; m.mesh = c; m.position = Vector3(-10, 6, 30); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new(); s.shader = Shader.new(); things.ridge = s; m.material_override = s; add_child(m)
	s.shader.code = """shader_type spatial; render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec3 hor : source_color = vec3(0.3); uniform float day = 0.0;
float h(float n){ return fract(sin(n*127.1)*43758.5453); } float n1(float x){ float i=floor(x); float f=fract(x); f=f*f*(3.0-2.0*f); return mix(h(i),h(i+1.0),f); }
float n2(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f); float a=h(i.x+i.y*57.0); float b=h(i.x+1.0+i.y*57.0); float c=h(i.x+i.y*57.0+57.0); float d=h(i.x+i.y*57.0+58.0); return mix(mix(a,b,f.x),mix(c,d,f.x),f.y); }
void fragment(){ float y=(0.5-UV.y)*68.0-11.0; float X=UV.x*1351.0; float top=3.5+4.0*n1(X*0.013+3.0)+2.6*n1(X*0.06)+2.2*n1(X*0.21)+1.5*n1(X*0.6)+0.8*n1(X*1.9); float br=n2(vec2(X*1.1,y*1.4)); if(y>top-br*2.2*smoothstep(top-4.5,top,y)) discard;
 float t=n2(vec2(X*0.35,y*0.5)); vec3 c=mix(vec3(0.055,0.060,0.045),vec3(0.20,0.15,0.08),step(0.55,t)*0.8)*(0.6+0.7*n2(vec2(X*1.7,y*1.9))); ALBEDO=mix(hor*0.22,c*1.5,day)*0.9+hor*0.18*day; }"""
func _shrubs(ms: Dictionary) -> void:
	var hol := []; var base := Vector3(1.22, Y0, 5.35)
	for q in [[0.0, 1.35, 1.1], [0.62, 1.5, 1.1], [1.25, 1.25, 0.95], [1.75, 0.85, 0.75]]:
		for i in 3: hol.append(Transform3D(Basis(Vector3.UP, i * 2.1 + q[0]).scaled(Vector3(q[1], q[2], q[1])), base + Vector3(cos(i * 2.1) * 0.13, q[0], sin(i * 2.1) * 0.13)))
	var hm := multi(ms.hedge_lo, hol, 70.0); soft.append(hm); var hl: ShaderMaterial = Mats.surface("hedge_leaf").duplicate(); hl.set_shader_parameter("tint", Color(1.15, 1.5, 1.4)); hm.material_override = null
	for i in hm.multimesh.mesh.get_surface_count(): if hm.multimesh.mesh.surface_get_material(i) == Mats.surface("hedge_leaf"): var m2: Mesh = hm.multimesh.mesh.duplicate(); m2.surface_set_material(i, hl); hm.multimesh.mesh = m2
	var b := StaticBody3D.new(); add_child(b); var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 0.55; s.height = 2.4; c.shape = s; c.position = base + Vector3(0, 1.0, 0); b.add_child(c)
	var ro := []; var fl := MultiMesh.new(); fl.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(0.10, 0.10); q.material = Mats.surface("leaf_red"); fl.mesh = q; fl.instance_count = 60; var k := 0
	for p in [Vector3(4.05, Y0 - 0.05, 6.75), Vector3(-2.45, Y0 - 0.05, 6.35), Vector3(0.55, Y0 - 0.05, 6.9)]:
		for i in 5: var a := i * 1.3; ro.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3(0.62, 0.55, 0.62)), p + Vector3(cos(a) * 0.24, 0.25 * (i % 3), sin(a) * 0.24)))
		for i in 20: var a := i * 2.4; fl.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(randf_range(-1.2, -0.2), a, 0)), p + Vector3(cos(a) * randf_range(0.2, 0.5), randf_range(0.45, 1.0), sin(a) * randf_range(0.2, 0.5)))); k += 1
	soft.append(multi(ms.hedge_lo, ro, 60.0)); var fi := MultiMeshInstance3D.new(); fi.multimesh = fl; add_child(fi); fi.visibility_range_end = 40.0
	var li := []; for i in 70: li.append(Transform3D(Basis(Vector3.UP, i * 1.7).scaled(Vector3.ONE * 1.1), Vector3(randf_range(0.35, 2.0), Y0 + 0.03, randf_range(4.6, 7.2))))
	for i in 240: var a := randf() * TAU; var r := 1.6 + 5.0 * sqrt(randf()); var p := on(things.tree.x + cos(a) * r, things.tree.z + sin(a) * r, 0.015); li.append(Transform3D(Basis(Vector3.UP, a * 3.0).scaled(Vector3.ONE * randf_range(0.9, 1.6)), p))
	multi(ms.leaf_litter, li, 45.0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _ivy(ms: Dictionary) -> void:   # climbs the cottonwood from head height up
	var L := []; var t: Vector3 = things.tree
	for i in 190: var h := 1.9 + 6.4 * pow(i / 190.0, 0.85); var a := i * 2.399 + sin(h * 2.0); var r := lerpf(1.02, 0.72, (h - 1.9) / 6.4); L.append(Transform3D(Basis(Vector3.UP, -a).scaled(Vector3.ONE * randf_range(0.42, 0.72) * (1.0 - 0.35 * (h - 1.9) / 6.4)), t + Vector3(cos(a) * r, h - 0.4, sin(a) * r)))
	soft.append(multi(ms.hedge_lo, L, 90.0))
func _trunk(b: StaticBody3D, p: Vector3, r: float) -> void:
	var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = r; s.height = 6.0; c.shape = s; c.position = p + Vector3(0, 2.5, 0); b.add_child(c)
func multi(m: Mesh, xs: Array, far: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = m; var c := Vector3.ZERO
	for x in xs: c += x.origin
	c /= xs.size(); mm.instance_count = xs.size()
	for i in xs.size(): var x: Transform3D = xs[i]; x.origin -= c; mm.set_instance_transform(i, x)
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; add_child(n); n.position = c; n.visibility_range_end = far; n.visibility_range_end_margin = 6.0; return n
func ear() -> void:
	if Game.flag("said_f10"): Game.toast.emit("Something in there is listening back."); Snd.ui("heart" if false else "breath_out", -12.0, 0.6); return
	once("f10")
func _yard() -> void:
	# the twin dishes
	things.dish = []
	for d in lay.dishes:
		var n := Node3D.new(); add_child(n); n.position = Vector3(d[0], d[1], d[2]); var post := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.035; y.bottom_radius = 0.045; y.height = 1.7; post.mesh = y; post.position.y = 0.85; post.material_override = Mats.surface("iron"); n.add_child(post)
		var h := Node3D.new(); n.add_child(h); h.position.y = 1.7; h.rotation_degrees.y = 152.0; var b := prop("dish", Vector3(0, -0.35, 0), 0, {"par": h, "s": 1.15, "prompt": "Satellite dish", "act": use_dish.bind(things.dish.size())}); b.collision_layer |= 1; var box := box_body(Vector3(d[0], d[1] + 0.9, d[2]), Vector3(0.5, 1.8, 0.5)); box.collision_layer = 1 | 2; act_on(box, "Satellite dish", use_dish.bind(things.dish.size())); things.dish.append({"n": n, "h": h, "t": 0.0, "done": false, "y0": 152.0, "box": box, "b": b})
	# the spare key under the geraniums
	for q in [[-1.75, 0], [-0.02, 1]]:
		var p := prop("planter_pot_clay", Vector3(q[0], 0.48, 5.25), 0, {"prompt": "Geraniums", "act": pot.bind(q[1]), "move": 1, "s": 1.1}); var fl := multi(things.pm.hedge_lo, [Transform3D(Basis().scaled(Vector3(0.34, 0.36, 0.34)), Vector3.ZERO)], 40.0); fl.reparent(p); fl.position = Vector3(0, 0.2, 0); if q[1] == 1: things.pot = p
		for i in 9: var m := MeshInstance3D.new(); var s := QuadMesh.new(); s.size = Vector2(0.13, 0.13); m.mesh = s; m.material_override = Mats.surface("leaf_red"); m.position = Vector3(sin(i * 2.4) * 0.12, 0.52 + 0.05 * sin(i * 5.0), cos(i * 2.4) * 0.12); m.rotation_degrees = Vector3(-60, i * 40, 0); p.add_child(m)
	things.key = _key(); add_child(things.key); things.key.position = Vector3(-0.02, 0.487, 5.25); things.key.visible = false
	prop("covered_car", at(-7.6, 6.4), 42, {"prompt": "Mom's car", "act": func(): Snd.at("cloth", at(-7.6, 6.4, 0.8), -4.0); Game.toast.emit("He never sold it. The cover is new.")}); prop("tree_stump_01", on(-9.0, 7.4, -0.1), 20, {"s": 0.6}); prop("dead_tree_trunk", at(33, -9, 0.0), 80); prop("mailbox", at(24.6, 36.0), 0) if ResourceLoader.exists("res://assets/props/mailbox.glb") else null
	for q in [[37.4, 1.6, 5, 0], [38.7, 0.2, 9, 0], [40.0, -1.2, 3, 0], [38.6, 2.9, 12, 0], [39.9, 1.5, 6, 0], [41.2, 0.1, 8, 0], [38.2, 1.5, 4, 1.62], [39.6, 0.2, 7, 1.62]]: prop("hay_round", at(q[0], q[1], -0.05 + q[3]), q[2] - 5)
	# washing line, with washing on it
	var a := on(11.2, -2.4); var b2 := on(18.2, -4.6)
	for p in [a, b2]: boxm(Vector3(0.1, 2.3, 0.1), p + Vector3(0, 1.1, 0), Mats.surface("grey_wood")); boxm(Vector3(0.09, 0.09, 1.1), p + Vector3(0, 2.15, 0), Mats.surface("grey_wood"), self, Vector3(0, rad_to_deg(-atan2(b2.z - a.z, b2.x - a.x)), 0))
	var sh := Shader.new(); sh.code = "shader_type spatial; render_mode cull_disabled; global uniform float wind; global uniform float wind_t; uniform sampler2D n:hint_normal,repeat_enable; void vertex(){ float k=1.0-UV.y; k=UV.y; float w=(0.08+wind*0.95)*k*k; VERTEX.z+=w*(0.55+0.35*sin(wind_t*2.6+VERTEX.x*2.3+VERTEX.y*1.7)+0.12*sin(wind_t*7.0+VERTEX.x*6.0)); VERTEX.y+=w*w*0.35; } void fragment(){ vec3 d=normalize(cross(dFdx(VERTEX),dFdy(VERTEX))); NORMAL=FRONT_FACING?d:d; if(dot(NORMAL,VIEW)<0.0) NORMAL=-NORMAL; ALBEDO=vec3(0.60,0.60,0.57)*(0.86+0.14*sin(UV.y*3.0)); ROUGHNESS=0.95; BACKLIGHT=vec3(0.30); }"
	for i in 4:
		var t := 0.17 + i * 0.22; var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(1.25, 1.55); q.orientation = PlaneMesh.FACE_Z; q.subdivide_width = 14; q.subdivide_depth = 16; m.mesh = q; var mt := ShaderMaterial.new(); mt.shader = sh; m.material_override = mt; add_child(m); var p := a.lerp(b2, t); m.position = p + Vector3(0, 2.12 - 0.775, 0); m.rotation.y = -atan2(b2.z - a.z, b2.x - a.x); sheets.append(m)
	var ln := box_body((a + b2) / 2 + Vector3(0, 1.9, 0), Vector3(7.0, 0.7, 0.5)); ln.rotation.y = -atan2(b2.z - a.z, b2.x - a.x); act_on(ln, "Washing line", func(): once("f06")); for o in [-0.45, 0.45]: var dr := Vector3(b2.x - a.x, b2.y - a.y, b2.z - a.z); boxm(Vector3(dr.length(), 0.008, 0.008), (a + b2) / 2 + Vector3(0, 2.18, 0) + Vector3(-dr.z, 0, dr.x).normalized() * o, Mats.plain(Color("8a8a84")), self, Vector3(0, rad_to_deg(-atan2(dr.z, dr.x)), rad_to_deg(asin(dr.y / dr.length()))))
	# fences: thick posts and a top rail by the barn and the lane, old wire everywhere else
	var posts := []; var rails := []; var thin := []; var wires := []; var fb := StaticBody3D.new(); add_child(fb)
	for wi in 2:
		for f in (lay.rail if wi == 0 else lay.wire):
			for i in f.size() - 1:
				var p0 := Vector2(f[i][0], f[i][1]); var p1 := Vector2(f[i + 1][0], f[i + 1][1]); var L := p0.distance_to(p1); var n := maxi(1, roundi(L / (2.5 if wi == 0 else 3.4))); var ang := -atan2(p1.y - p0.y, p1.x - p0.x)
				for j in n + 1:
					var p := p0.lerp(p1, float(j) / n); var lean := Basis(Vector3.UP, randf() * 6.0) * Basis(Vector3.RIGHT, randf_range(-0.05, 0.05)); (posts if wi == 0 or j == 0 or j == n else thin).append(Transform3D(lean, on(p.x, p.y, 0.6)))
				for j in n:
					var q0 := p0.lerp(p1, float(j) / n); var q1 := p0.lerp(p1, float(j + 1) / n); var w0 := on(q0.x, q0.y); var w1 := on(q1.x, q1.y); var d := w1 - w0; var B := Basis(Vector3.UP, ang) * Basis(Vector3.BACK, asin(clampf(d.y / d.length(), -1, 1)))
					if wi == 0:
						rails.append(Transform3D(B * Basis().scaled(Vector3(d.length() + 0.1, 1, 1)), (w0 + w1) / 2 + Vector3(0, 1.12, 0)))
						if j == 0 or j == n - 1:   # the short diagonal braces
							var sg := 1.0 if j == 0 else -1.0; var foot := (w0 if j == 0 else w1) + d.normalized() * sg * 1.05 + Vector3(0, 0.12, 0); var top := (w0 if j == 0 else w1) + Vector3(0, 1.0, 0); var e := foot - top; rails.append(Transform3D(Basis(Vector3.UP, ang) * Basis(Vector3.BACK, atan2(e.y, e.dot(d.normalized()))) * Basis().scaled(Vector3(e.length(), 0.8, 0.8)), (foot + top) / 2))
					for y in [0.35, 0.68, 1.0]: wires.append(Transform3D(B * Basis().scaled(Vector3(d.length(), 1, 1)), (w0 + w1) / 2 + Vector3(0, y - (0.0 if wi == 0 else 0.03), 0)))
				var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(L, 3.0, 0.2); c.shape = s; var mid := (p0 + p1) / 2; c.position = on(mid.x, mid.y, 1.0); c.rotation.y = ang; fb.add_child(c)
	var wood := fabric("wood_planks_grey", Color("8a8378"), 1.5); var pm := CylinderMesh.new(); pm.top_radius = 0.085; pm.bottom_radius = 0.10; pm.height = 1.6; pm.radial_segments = 8; pm.material = wood; multi(pm, posts, 100.0); var tm := CylinderMesh.new(); tm.top_radius = 0.045; tm.bottom_radius = 0.055; tm.height = 1.5; tm.radial_segments = 6; tm.material = wood; multi(tm, thin, 90.0)
	var rm := CylinderMesh.new(); rm.top_radius = 0.06; rm.bottom_radius = 0.065; rm.height = 1.0; rm.radial_segments = 7; rm.material = wood; var rr := []; for t in rails: rr.append(t * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3.ZERO)); 
	multi(rm, rr, 90.0); var wm := BoxMesh.new(); wm.size = Vector3(1, 0.006, 0.006); wm.material = Mats.plain(Color("6a655f"), 0.6, 0.5); multi(wm, wires, 26.0)
	var rw := []; var g0 := Vector2(lay.hedges[0][2], lay.hedges[0][3]); var g1 := Vector2(lay.hedges[1][0], lay.hedges[1][1])   # the low stone edge in the gap
	for i in 9: var p := g0.lerp(g1, (i + 0.5) / 9.0); boxm(Vector3(randf_range(0.34, 0.5), 0.24, 0.3), on(p.x, p.y, 0.05), Mats.surface("stone_wall"), self, Vector3(randf_range(-4, 4), randf_range(-20, 20), randf_range(-4, 4)))
	for q in [["chained", at(9.3, 32.9), -58.5, 5.4], ["gate", at(18.4, 37.4), -82.5, 6.4]]: _gate(q)
	note(at(21.5, 39.6, 1.25), Vector3(0, 10, 0), "Nell", "They don't mean you harm. They're only standing where it put them.\n\nBut they'd like the company.\n\nKEEP THE LIGHT ON THEM.\nWalk, don't run. Count them. If the count changes, don't stop.\n\nDad", "field_note", Vector2(0.24, 0.32))
func _gate(q: Array) -> void:
	var b := AnimatableBody3D.new(); b.sync_to_physics = false; add_child(b); var L: float = q[3]; var d := Vector3(1, 0, 0).rotated(Vector3.UP, deg_to_rad(q[2])); b.position = q[1] - d * L / 2; b.position.y = ground(b.position.x, b.position.z) + 0.05; b.rotation_degrees.y = q[2]; var m: Material = Mats.surface("iron") if q.size() < 5 else Mats.plain(q[4], 0.55, 0.3); for y in [0.25, 0.55, 0.85, 1.15]: boxm(Vector3(L, 0.045, 0.045), Vector3(L / 2, y, 0), m, b)
	for x in [0.03, L * 0.5, L - 0.03]: boxm(Vector3(0.05, 1.0, 0.05), Vector3(x, 0.7, 0), m, b)
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(L, 1.4, 0.12); c.shape = s; c.position = Vector3(L / 2, 0.7, 0); b.add_child(c); b.collision_layer = 3
	if q[0] != "gate": act_on(b, "Gate", func(): Snd.at("chain", b.global_position + d * L, 0.0); Game.make_noise(b.global_position, 8.0, "chain"); Game.toast.emit("Chained. The padlock is on the other side."))
	else: things.gate = b; act_on(b, "Gate", func(): use_gate())
func use_gate() -> void:
	if not Game.flag("gate_ok"): Snd.at("chain", things.gate.global_position, -3.0); Game.toast.emit("There's no reason to go out in the corn."); return
	if Game.flag("gate"): return
	Snd.at("door_open", things.gate.global_position, 0.0, 30.0, 0.7); Game.make_noise(things.gate.global_position, 9.0, "gate"); create_tween().tween_property(things.gate, "rotation_degrees:y", things.gate.rotation_degrees.y - 100.0, 1.8).set_trans(Tween.TRANS_SINE); Game.set_flag("gate")
func _key() -> Node3D:
	var n := Node3D.new(); var m := Mats.surface("brass"); boxm(Vector3(0.05, 0.004, 0.007), Vector3(0.02, 0, 0), m, n); boxm(Vector3(0.007, 0.004, 0.016), Vector3(0.04, 0, 0.008), m, n); var t := MeshInstance3D.new(); var r := TorusMesh.new(); r.inner_radius = 0.008; r.outer_radius = 0.014; t.mesh = r; t.position.x = -0.016; t.material_override = m; n.add_child(t); return n
func pot(i: int) -> void:
	var p: Node3D = things.pot if i == 1 else null
	if i == 0: Snd.at("drop_wood_1", Vector3(-1.75, 0.6, 5.2), -10.0, 10.0, 1.4); Game.toast.emit("Just dirt under this one."); return
	if Game.flag("pot"): return
	Snd.at("scrape_1", p.global_position, -10.0); create_tween().tween_property(p, "position", p.position + Vector3(0.26, 0, 0.05), 0.5).set_trans(Tween.TRANS_SINE); things.key.visible = true; Game.set_flag("pot")
	var b := box_body(Vector3(-0.02, 0.5, 5.25), Vector3(0.18, 0.12, 0.18)); act_on(b, "Take the key", func(): Game.give("housekey"); Snd.ui("keys", -6.0); things.key.queue_free(); b.queue_free(); Game.set_flag("housekey"))
func use_dish(i: int) -> void:
	if not Game.has("crank"): once("f07") if not Game.flag("said_f07") else Game.toast.emit("It needs the crank."); return
	Game.set_flag("dish_try_%d" % i)
func turn_dish(i: int, dt: float) -> bool:
	var d: Dictionary = things.dish[i]; if d.done: return true
	d.t = minf(1.0, d.t + dt / 11.0); var to: Vector3 = things.tree - d.n.global_position; d.h.rotation_degrees.y = lerpf(d.y0, rad_to_deg(atan2(to.x, to.z)), smoothstep(0, 1, d.t)); d.h.rotation_degrees.x = lerpf(0.0, 26.0, d.t)
	if d.t >= 1.0: d.done = true
	return d.done
func _fog() -> void:
	fogm = ShaderMaterial.new(); fogm.shader = load("res://shaders/fogcard.gdshader"); fogm.set_shader_parameter("puff", Mats.tex("puff.png")); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(1, 1); q.material = fogm; mm.mesh = q; mm.instance_count = 80; fog = MultiMeshInstance3D.new(); fog.multimesh = mm; fog.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fog.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); add_child(fog)
	for i in 80: fog_pts.append(Vector3(randf_range(-22, 22), randf_range(-0.2, 2.2), randf_range(-22, 22)))
	_apply()
func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	var c := cam.global_position; var id := move_toward(indoor, 1.0 if inside(c) else 0.0, dt * 1.6)
	if id != indoor: indoor = id; _amb()
	zone_t -= dt; if zone_t < 0.0 and Game.player: zone_t = 0.25; _zones(c)
	if fog:
		fog.visible = not inside(c) and cur.ca > 0.001
		if fog.visible:
			var w := Vector3(0.86, 0, 0.5) * (0.25 + Snd.wind * 2.4) * dt
			for i in fog.multimesh.visible_instance_count:
				var p := fog_pts[i] + w * (0.6 + (i % 5) * 0.2); p.x = wrapf(p.x - c.x, -22, 22) + c.x; p.z = wrapf(p.z - c.z, -22, 22) + c.z; fog_pts[i] = p; var s := 5.0 + (i % 7) * 1.3; var gy := ground(p.x, p.z) + p.y + 0.6
				if inside(Vector3(p.x, 1.0, p.z)) or space_at(Vector3(p.x, 1.0, p.z)) in ["stable", "shed", "crawl"]: gy = -60.0
				fog.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(s, s * 0.62, 1)), Vector3(p.x, gy, p.z)))
	for k in lamps:
		var a: Dictionary = lamps[k]; if not (a.on and power): continue
		var d := c.distance_to(a.n.global_position); a.l.visible = d < (13.0 if indoor > 0.5 else 32.0); a.l.shadow_enabled = d < 6.5 and Game.sets.quality > 0
		a.f = maxf(0.0, a.f - dt); a.l.light_energy = a.e * ((0.15 if randf() < 0.5 else 1.0) if a.f > 0.0 else (1.0 - 0.75 * Snd.hush + 0.02 * sin(Time.get_ticks_msec() * 0.02)))

func _pairs(d: Dictionary) -> Array: return d.keys().map(func(k): return [k, d[k]])
