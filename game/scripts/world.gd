extends Node3D
## The farm. Built from generated geometry, real elevation and scanned props.
const HOUSE_Y := 0.5
const UP := 3.42
const CEL := -2.1
const Y0 := -0.62        # the lawn at the front door
const YP := -1.6         # the ground under the porch
const KF := 0.18         # the kitchen is a step down
const MC := 0.6691306    # the map is turned 48 degrees to put the house square
const MS := 0.7431448
var lay: Dictionary
var H: PackedFloat32Array
var M: PackedByteArray
var K: PackedFloat32Array   # metres from the old track and from the footpath, two numbers a cell
var cot_inv := Transform3D()   # kept, because the grass asks from another thread, and a node can't answer there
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
var cave_light := 0.05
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
var wind_hold := -1.0    # the film blows on the washing by hand
var reel_on := false
var reels_: Array = []
var cat: Node3D
var cat2: Node3D
var grey: Node3D
var photo_q: MeshInstance3D
var homestead: Homestead
var cave: Cave           # only while you are in it
var rooms: Rooms
var wagon_x: Transform3D
var tree_x: Transform3D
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
	_buildings(); rooms = Rooms.new(); add_child(rooms); rooms.setup(self); await progress.call(0.38, "Hanging the doors")
	_leaves(); rooms.doors(); await progress.call(0.46, "Setting the table")
	rooms.fill(); _cats(); await progress.call(0.66, "Planting the field")
	_plants(); await progress.call(0.86, "Lighting nothing")
	_yard(); _treeline(); _lamps(); homestead = Homestead.new(); add_child(homestead); homestead.setup(self); woods = Woods.new(); add_child(woods); woods.setup(self); _fog(); quality(); await progress.call(0.94, "Listening")
# ---- queries
func ground(x: float, z: float) -> float:
	var u := clampf(x * 2.0 + 320.0, 0.0, 639.0); var v := clampf(z * 2.0 + 280.0, 0.0, 639.0); var i := int(u); var j := int(v); var fu := u - i; var fv := v - j; var k := j * 641 + i
	return lerpf(lerpf(H[k], H[k + 1], fu), lerpf(H[k + 641], H[k + 642], fu), fv)
func mask(x: float, z: float) -> Color:
	var i := clampi(roundi(x * 2.0 + 320.0), 0, 640); var j := clampi(roundi(z * 2.0 + 280.0), 0, 640); var k := (j * 641 + i) * 4; return Color8(M[k], M[k + 1], M[k + 2], M[k + 3])
func _paths() -> void:
	var by := FileAccess.get_file_as_bytes("res://assets/world/paths.bin"); K.resize(321 * 321 * 2); for i in K.size(): K[i] = by.decode_half(i * 2)
	things.paths = ImageTexture.create_from_image(Image.create_from_data(321, 321, false, Image.FORMAT_RGH, by))
## Metres from the middle of the old track through the woods. Negative on the house side.
func track(x: float, z: float) -> float:
	var i := clampi(roundi(x + 160.0), 0, 320); var j := clampi(roundi(z + 140.0), 0, 320); return K[(j * 321 + i) * 2]
func foot(x: float, z: float) -> float:
	var i := clampi(roundi(x + 160.0), 0, 320); var j := clampi(roundi(z + 140.0), 0, 320); return absf(K[(j * 321 + i) * 2 + 1])
func on(x: float, z: float, up := 0.0) -> Vector3: return Vector3(x, ground(x, z) + up, z)
func start_at() -> Vector3: return on(-14.2, 30.5, 0.05)   # just inside the lane, by your car
## Map position: metres east and south of the house, as read off the satellite picture.
func at(x: float, z: float, up := 0.0) -> Vector3: return on(x * MC - z * MS + 1.7, x * MS + z * MC, up)
func space_at(p: Vector3) -> String:
	if Cave.holds(p): return "cave"
	if QuietRooms.holds(p): return "padded"
	if p.x > -6.0 and p.x < 6.7 and p.z > -3.75 and p.z < 5.5 and p.y < 8.7:
		if p.x > 0.7 and p.z > 3.1 and p.y < 6.0: return "crawl" if p.y < 0.35 else "porch"
		if p.y < 0.1: return "cellar"
		if p.y > 6.0: return "attic"
		if p.y > 3.2 and p.x > -0.36 and p.x < 0.45 and p.z > 1.38 and p.z < 2.9 and p.y < 5.2: return "closet"
		if p.x > -2.2 and p.x < 0.5 and (p.z < 1.24 or p.y > 3.2): return "hall"
		if p.y > 3.2 and p.x > 0.7 and p.x < 3.7 and p.z > -0.14: return "bath"
		return "room"
	if p.y > 0.0 and p.y < 2.7 and p.x > 3.2 and p.x < 8.5 and p.z > -9.85 and p.z < -0.85 and (p.z < -3.67 and p.x < 8.35 or p.x > 6.8): return "closet" if p.x > 6.72 and p.z < -8.2 else "room"
	var b: Vector3 = barn_x.affine_inverse() * p
	if absf(b.x) < 11.45 and absf(b.z) < 7.0 and b.y > -0.8 and b.y < 13.0: return "barn" if b.y > 2.5 else ("stable" if b.z < 5.4 else "porch")
	var s: Vector3 = shed_x.affine_inverse() * p
	if absf(s.x) < 3.7 and absf(s.z) < 2.4 and s.y < 3: return "shed"
	if woods and woods.in_smoke(p): return "shed"
	var w: Vector3 = wagon_x.affine_inverse() * p; if absf(w.x) < 4.7 and absf(w.z) < 3.5 and w.y > -0.5 and w.y < 3.5: return "shed"
	if p.x < -8.0 and p.x > -16.0 and p.z < -7.0: var t: Vector3 = tree_x.affine_inverse() * p; if t.x > -1.75 and t.x < 1.25 and absf(t.z) < 1.4 and t.y > 2.3 and t.y < 5.0: return "shed"
	if p.x < -15.0 and p.z < -14.0: var q: Vector3 = cot_inv * p; if q.x > -4.6 and q.x < 4.6 and q.z > 2.1 and q.z < 4.2: return "porch"
	var m := mask(p.x, p.z)
	if p.z < -28.0 and p.x < 95.0 and (m.b > 0.4 or absf(track(p.x, p.z)) < 3.5) or m.b > 0.6 and Vector2(p.x - lay.cottonwood[0], p.z - lay.cottonwood[2]).length() > 9.0: return "woods"
	return "field" if m.g > 0.5 and Vector2(p.x - lay.pool[0], p.z - lay.pool[2]).length() > 4.0 else "yard"
func surface_at(p: Vector3) -> String:
	match space_at(p):
		"padded": return "foam"
		"cave": return "water" if cave and cave.wet(p) else "stone"
		"cellar": return "stone"
		"room", "hall", "closet", "bath", "attic": return "wood"
		"barn": return "hay" if randf() < 0.35 else "wood"
		"stable": return "hay"
		"shed": return "wood" if p.x > 15.0 and p.z > 14.0 or p.y > 2.0 else "stone"
		"porch": return "wood" if p.x > -15.0 or p.z > -10.0 else "stone"
		"crawl": return "gravel"
	if laid(p.x, p.z): return "stone"
	var m := mask(p.x, p.z)
	if m.r > 0.5: return "gravel"
	if m.g > 0.5: return "corn"
	return "leaves" if m.b > 0.4 or randf() < 0.18 else "grass"
## Stone or concrete underfoot: the walks, the steps and the patio.
const WALKS := [[0.40, Vector2(-14.3, 10.5), Vector2(-10, 9.75), Vector2(-6.2, 9.05), Vector2(-4.1, 8.75)], [0.80, Vector2(-4.1, 8.75), Vector2(-1.2, 8.5), Vector2(1.4, 8.05), Vector2(4.0, 7.75), Vector2(7.1, 7.35)], [0.36, Vector2(-3.0, 9.4), Vector2(-4.4, 11.4), Vector2(-5.6, 13.6)], [0.52, Vector2(7.1, 7.35), Vector2(8.2, 6.7), Vector2(8.85, 5.4), Vector2(8.9, 3.4), Vector2(8.75, 1.9)], [0.48, Vector2(8.9, 2.2), Vector2(9.45, -0.4), Vector2(9.6, -3.2), Vector2(9.55, -6.4), Vector2(9.2, -9.4), Vector2(7.9, -11.0), Vector2(5.2, -11.3), Vector2(1.8, -10.6)]]
func laid(x: float, z: float) -> bool:
	if x < -15.0 or x > 10.5 or z < -12.0 or z > 14.5: return false
	if x > -8.35 and x < 3.25 and z > -9.55 and z < -3.8 or x > -3.9 and x < -1.7 and z > 5.5 and z < 8.4 or x > 0.7 and x < 2.1 and z > 5.5 and z < 7.5 or x > 3.8 and x < 6.6 and z > 5.5 and z < 7.0 or x > 6.9 and x < 8.35 and z > -0.9 and z < 1.0: return true
	var p := Vector2(x, z); for w in WALKS:
		for i in range(1, w.size() - 1): if Geometry2D.get_closest_point_to_segment(p, w[i], w[i + 1]).distance_to(p) < w[0]: return true
	return false
func paved(x: float, z: float) -> bool:   # nothing grows here
	if x > -6.15 and x < 6.85 and z > -3.9 and z < 5.65 or x > 3.15 and x < 8.6 and z > -9.9 and z < -0.8 or laid(x, z): return true
	if x > -50.1 and x < -26.9 and z > 1.7 and z < 19.0: return true
	var k: Array = lay.bank; if z > k[2] and z < k[3] + 0.3 and (absf(x - k[0]) < 0.55 or absf(x - k[1]) < 0.55): return true
	if Vector2(x - lay.pool[0], z - lay.pool[2]).length() < 2.9: return true
	if x > 10.4 and x < 16.1 and z > -10.6 and z < -2.9 and fposmod(x * 7.3 + z * 3.1, 1.0) < 0.85: return true   # worn bare under the shelter
	if x > 19.8 and x < 28.0 and z > 7.2 and z < 18.2 and fposmod(x * 5.1 + z * 9.7, 1.0) < 0.88: return true    # and where the dog was kept
	for e in [[shed_x, 3.9, 2.6], [wagon_x, 4.8, 3.6], [woods.smoke_x if woods else shed_x, 2.3, 2.2]]: var s: Vector3 = e[0].affine_inverse() * Vector3(x, 0, z); if absf(s.x) < e[1] and absf(s.z) < e[2]: return true
	var l: Vector3 = wagon_x.affine_inverse() * Vector3(x, 0, z); if l.x > -4.5 and l.x < 1.4 and l.z > 3.4 and l.z < 4.6: return true
	if things.has("cottage"): var q: Vector3 = cot_inv * Vector3(x, 0, z); if q.x > -4.8 and q.x < 8.9 and q.z > -4.4 and q.z < 2.35 or q.x > -4.8 and q.x < 4.7 and q.z > 0.0 and q.z < 4.35: return true
	return false
func inside(p: Vector3) -> bool: return space_at(p) in ["room", "hall", "closet", "bath", "cellar", "attic", "padded", "cave"]
# ---- sky and light
func _sky() -> void:
	env = Environment.new(); sky = ShaderMaterial.new(); sky.shader = load("res://shaders/sky.gdshader"); var s := Sky.new(); s.sky_material = sky; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.45; env.fog_enabled = true; env.fog_sky_affect = 0.75; env.fog_height = 3.0; env.fog_height_density = 0.035; env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_bloom = 0.04; env.glow_hdr_threshold = 0.95
	we = WorldEnvironment.new(); we.environment = env; add_child(we)
	sun = DirectionalLight3D.new(); sun.shadow_enabled = true; sun.shadow_blur = 1.4; sun.directional_shadow_blend_splits = true; sun.shadow_normal_bias = 1.4; add_child(sun)
func quality() -> void:
	var q: int = Game.sets.quality; var vp := get_viewport(); var fwd := RenderingServer.get_current_rendering_method() == "forward_plus"
	if Game.hud: Game.hud.post.material.set_shader_parameter("sharp", 0.0 if q > 0 and fwd else 0.42)   # the good upscaler is desktop only
	vp.scaling_3d_scale = [0.55, 0.78, 0.9, 1.0][q]; vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if q > 0 and fwd else Viewport.SCALING_3D_MODE_BILINEAR; vp.fsr_sharpness = 0.35; vp.texture_mipmap_bias = [-0.6, -0.3, -0.1, 0.0][q]; vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if q < 2 else (DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q < 3 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS); sun_far = [22.0, 30.0, 70.0, 110.0][q]; sun.directional_shadow_max_distance = sun_far
	env.volumetric_fog_enabled = fwd and q >= 2; env.ssao_enabled = fwd and q >= 2; env.ssao_intensity = 2.2; env.ssil_enabled = fwd and q >= 3; env.ssr_enabled = fwd and q >= 3; env.sdfgi_enabled = false; env.glow_enabled = q > 0
	if fog: fog.multimesh.visible_instance_count = [22, 40, 34 if env.volumetric_fog_enabled else 60, 40 if env.volumetric_fog_enabled else 80][q]
	if grass: grass.set_quality(q)
	near_in = [8.5, 10.0, 17.0, 20.0][q]
	for n in soft: if is_instance_valid(n): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for n in tiny: if is_instance_valid(n): n.visibility_range_end = tiny[n] * [0.5, 0.65, 1.0, 1.2][q]
	env.tonemap_exposure = 1.45 * Game.sets.bright
var sun_far := 45.0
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
	sun.light_color = cur.lc; sun.light_specular = lerpf(0.10, 0.6, cur.day)   # the moon was lighting the tin roof like a lamp
	sun.look_at_from_position(Vector3(cur.dir).rotated(Vector3.UP, deg_to_rad(-48.0)) * 50.0, Vector3.ZERO); _amb()
	env.fog_light_color = cur.fc; env.fog_density = cur.fd * fog_mul; env.fog_sky_affect = 0.75; env.volumetric_fog_albedo = Color(0.85, 0.88, 0.92); env.volumetric_fog_density = cur.fd * 0.55 * fog_mul; env.volumetric_fog_length = 48.0; env.volumetric_fog_ambient_inject = 0.25; env.volumetric_fog_anisotropy = 0.35
	if things.has("ridge"): things.ridge.set_shader_parameter("hor", cur.hor); things.ridge.set_shader_parameter("day", cur.day)
	Snd.day = cur.day; Snd.insects = cur.ins; far_corn(false); far_trees()
	if fogm: fogm.set_shader_parameter("col", cur.card); fogm.set_shader_parameter("amount", cur.ca * fog_mul)
	var sl: StandardMaterial3D = Mats.surface("slit"); sl.albedo_color = Color(cur.hor.r, cur.hor.g, cur.hor.b) * (2.2 if cur.day < 0.2 else 1.1); sl.albedo_color.a = 1.0
func _amb() -> void:   # indoors the sky has no say
	var k := 1.0 - indoor * (1.0 if cur.day < 0.2 else 0.0); sun.light_energy = maxf(cur.le * k, 0.0005); sun.shadow_enabled = k > 0.02;   # left on, just barely: with no sun at all the phone renderer stops lighting ordinary materials
	sun.directional_shadow_max_distance = lerpf(sun_far, minf(sun_far, 18.0), indoor)
	env.ambient_light_color = cur.ac.lerp(Color(0.34, 0.33, 0.32), indoor * 0.8); env.ambient_light_energy = cur.ae * lerpf(1.0, 0.55, indoor)
	if cave: env.ambient_light_color = Color(0.42, 0.50, 0.58); env.ambient_light_energy = cave_light; sun.visible = false   # no sky at all, only enough to know which way is up
	else: sun.visible = true
	if Game.ruth: env.ambient_light_color = cur.ac.lerp(Color(0.80, 0.68, 0.52), indoor); env.ambient_light_energy = lerpf(cur.ae, 0.92, indoor)   # curtains open, and the sun in every room
## Only the floor you are on is drawn, plus whatever can be seen from it.
## On the cellar stairs. They run under the other stairs, so which flight you are on depends on how high your eyes are at that point.
func cellar_steps(p: Vector3) -> bool: return p.x < -1.12 and p.x > -2.3 and p.z > -2.45 and p.z < 1.35 and p.y < 0.5 + (1.15 - p.z) * 0.78
func zone_of(p: Vector3) -> String:
	if Cave.holds(p): return "cave"
	if QuietRooms.holds(p): return "padded"
	if p.x > -6.1 and p.x < 6.8 and p.z > -3.85 and p.z < 5.6:
		if p.y < 0.35 and p.x > 0.7 and p.z > 3.1: return "yard"
		return "cellar" if p.y < 0.1 else ("ground" if p.y < 3.2 else ("upper" if p.y < 6.0 else "attic"))
	if p.x > 3.2 and p.x < 8.6 and p.z > -9.9 and p.z < -0.8 and p.y < 3.0: return "kitchen"
	var s := space_at(p)
	if s == "shed" and p.x > 15.0 and p.z > 14.0: return "white"
	if s == "shed" and p.x < -8.0 and p.z < -7.0: return "tree"
	return {"barn": "loft", "stable": "stable", "shed": "shed", "cellar": "cellar"}.get(s, "yard")
func put_zone(n: Node3D, z: String) -> void:
	if not zoned.has(z): zoned[z] = []
	zoned[z].append(n)
var in_g := false        # whether the rooms are drawn from outside. Once they are, they stay a little longer, so that standing on the line doesn't flicker
var in_k := false
func _zones(c: Vector3) -> void:
	var z := zone_of(c); var v := {"yard": true}; var dh := Vector2(c.x - 0.35, c.z - 0.9).length(); var db := (barn_x.affine_inverse() * c); var ds := (shed_x.affine_inverse() * c); v[z] = true; var hall := c.x < 0.5 and c.x > -2.3
	match z:
		"ground": v["upper"] = hall and c.z < 2.6 or c.z > 3.0 and c.x > 0.7; v["cellar"] = doors.cellar.is_open and hall or cellar_steps(c); v["kitchen"] = c.x > 0.6 or c.z < -2.0
		"kitchen": v["ground"] = true
		"upper": v["ground"] = hall or c.z > 3.0 and c.x > 0.7; v["attic"] = c.x > -1.6 and c.x < 0.5 and c.z > 0.8
		"attic": v["upper"] = c.x > -2.6 and c.x < 2.2
		"cellar": v["yard"] = doors.crawl.is_open or cur.day > 0.3; v["ground"] = doors.cellar.is_open and c.x < 0.3 or c.x < -1.0 and c.z > -2.6 and c.z < 2.2
		"yard": var nk := Vector2(c.x - 5.8, c.z + 6.5).length(); in_g = dh < near_in + (2.0 if in_g else 0.0); in_k = nk < near_in + (2.0 if in_k else 0.0); v["ground"] = in_g; v["upper"] = in_g; v["kitchen"] = in_k; v["cellar"] = doors.crawl.is_open and dh < 13.0 or c.x > 0.4 and c.z > 2.9 and c.z < 12.0 and c.x < 9.0 and c.y < 2.4
	v["stable"] = v.has("stable") or (z in ["yard", "loft"] and absf(db.x) < 19 and absf(db.z) < 16); v["loft"] = v.has("loft") or (z in ["yard", "stable"] and absf(db.x) < 17 and absf(db.z) < 15); v["shed"] = v.has("shed") or (z in ["yard", "ground", "upper", "kitchen"] and Vector2(ds.x, ds.z).length() < 15.0)
	v["white"] = v.has("white") or z in ["yard", "ground", "upper"] and Vector2(c.x - wagon_x.origin.x, c.z - wagon_x.origin.z).length() < 15.0; v["tree"] = v.has("tree") or z == "yard" and Vector2(c.x - tree_x.origin.x, c.z - tree_x.origin.z).length() < 12.0
	for k in zoned:
		var on_: bool = v.get(k, false)
		for n in zoned[k]: if is_instance_valid(n) and n.visible != on_: n.visible = on_
	if grass: grass.visible = z in ["yard", "shed", "stable", "white", "tree"] or (z in ["ground", "kitchen"] and dh > 3.0) or z == "loft"
# ---- buildings
func _glb(n: String) -> Node3D:
	var g: Node3D = load("res://assets/world/%s.glb" % n).instantiate()
	for c in g.find_children("*", "CollisionShape3D", true, false): if c.shape is ConcavePolygonShape3D: c.shape.backface_collision = true   # solid from both sides
	return g
func _ground() -> void:
	var t := _glb("terrain"); add_child(t); var m := ShaderMaterial.new(); m.shader = load("res://shaders/terrain.gdshader")
	for k in _pairs({"grass": "leafy_grass", "leaf": "forest_leaves_03", "road": "gravel_road", "soil": "dry_mud_field_001", "mud": "brown_mud_leaves_01"}): m.set_shader_parameter(k[0] + "_d", Mats.tex(k[1] + "_d.jpg")); m.set_shader_parameter(k[0] + "_n", Mats.tex(k[1] + "_n.jpg"))
	things.terrain = m; m.set_shader_parameter("paths", things.paths); m.set_shader_parameter("masks", ImageTexture.create_from_image(Image.create_from_data(641, 641, false, Image.FORMAT_RGBA8, M)))
	for o in t.find_children("*", "MeshInstance3D", true, false): o.set_surface_override_material(0, m); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.create_trimesh_collision()
	var b := StaticBody3D.new(); add_child(b); b.name = "Limits"   # soft limits, out in the fog
	var L := [at(88, 104), at(88, -70), at(40, -98), Vector3(86, 0, -62), Vector3(80.5, 0, -66), Vector3(78.5, 0, -86)]; for q in range(6, lay.trail.size(), 6): var tq: Array = lay.trail[q]; if tq[0] < 76.0 and tq[0] > -74.0: var uq: Array = lay.trail[maxi(q - 1, 0)]; var dq := Vector2(uq[0] - tq[0], uq[2] - tq[2]).normalized(); L.append(Vector3(tq[0] + dq.y * 18.5, 0, tq[2] - dq.x * 18.5))
	L += [Vector3(-79.0, 0, -44), Vector3(-76.5, 0, -22), at(-68, 104), at(88, 104)]; things.limits = L
	for i in L.size() - 1:
		var p: Vector3 = L[i]; var q: Vector3 = L[i + 1]; p.y = 0; q.y = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(p.distance_to(q) + 0.6, 44, 0.6); c.shape = s; c.position = (p + q) / 2; c.rotation.y = -atan2(q.z - p.z, q.x - p.x); b.add_child(c)
func _buildings() -> void:
	var h := _glb("house"); add_child(h); Mats.dress(h)
	for o in h.find_children("House_*", "MeshInstance3D", true, false): if String(o.name).ends_with("C"): put_zone(o, "cellar")
	var place := func(n: Node3D, k: String) -> Transform3D: n.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(lay[k].yaw)), Vector3(lay[k].x, lay[k].y, lay[k].z)); return n.transform
	var b := _glb("barn"); add_child(b); Mats.dress(b); barn_x = place.call(b, "barn"); var s := _glb("shed"); add_child(s); Mats.dress(s); shed_x = place.call(s, "shed")
	var o := _glb("outbuildings"); add_child(o); Mats.dress(o); things.outb = o
	for k in [["Wagon", "wagon"], ["Cottage", "cottage"], ["Treehouse", "thouse"], ["Shelter", "shelter"], ["Doghouse", "doghouse"]]:
		for c in o.find_children(k[0] + "*", "", true, false): if c.get_parent() == o: things[{"thouse": "treehouse"}.get(k[1], k[1])] = c; place.call(c, k[1])
	cot_inv = things.cottage.transform.affine_inverse(); wagon_x = things.wagon.transform; tree_x = things.treehouse.transform; for q in [h, b, s, o]: Mats.shadows(q)
# ---- nothing walks through anything
var body_q: PhysicsShapeQueryParameters3D
func _body(r: float) -> PhysicsShapeQueryParameters3D:
	if body_q == null: body_q = PhysicsShapeQueryParameters3D.new(); var c := CylinderShape3D.new(); c.height = 1.3; body_q.shape = c; body_q.collision_mask = 1; body_q.margin = 0.0
	body_q.shape.radius = r; body_q.exclude = [Game.player.get_rid()] if Game.player else []; return body_q
## From a to b for something r wide, sliding along whatever is in the way: a wall, a hedge, a shut door, a parked car.
func squeeze(a: Vector3, b: Vector3, r := 0.28) -> Vector3:
	var from := a; var sp := get_world_3d().direct_space_state; var q := _body(r); var up := Vector3(0, 1.05, 0); var mo := Vector3(b.x - a.x, 0, b.z - a.z); if mo.length_squared() < 0.000001: return b
	for i in 2:
		q.transform = Transform3D(Basis(), a + up); q.motion = mo; var k := sp.cast_motion(q); if k[0] >= 1.0: a += mo; break
		if i == 0 and k[0] <= 0.0: q.motion = Vector3.ZERO; var out := unstick(a, r); if out.distance_squared_to(a) > 0.0001: return Vector3(move_toward(a.x, out.x, 0.06), b.y, move_toward(a.z, out.z, 0.06))   # already in something. Ease out of it
		q.transform.origin = a + up + mo * k[1]; q.motion = Vector3.ZERO; var h := sp.get_rest_info(q); a += mo * k[0]; if h.is_empty(): break
		var n := Vector3(h.normal.x, 0, h.normal.z); if n.length() < 0.2: break
		n = n.normalized(); mo = mo * (1.0 - k[0]); mo -= n * minf(0.0, mo.dot(n)); a += n * 0.004
	q.motion = Vector3.ZERO; q.transform.origin = Vector3(a.x, ground(a.x, a.z) if absf(ground(a.x, a.z) - b.y) < 0.9 else b.y, a.z) + up; if sp.intersect_shape(q, 1).is_empty(): return Vector3(a.x, b.y, a.z)
	var free := unstick(from, r); return from if free == from else Vector3(move_toward(from.x, free.x, 0.06), b.y, move_toward(from.z, free.z, 0.06))   # the ground may have dropped away and put its knees in a step. Or it was in something already, and has to ease out
## The nearest place to p where something r wide can stand without being inside anything.
func unstick(p: Vector3, r := 0.28) -> Vector3:
	var sp := get_world_3d().direct_space_state; var q := _body(r); q.motion = Vector3.ZERO; var up := Vector3(0, 1.05, 0); q.transform = Transform3D(Basis(), p + up); if sp.intersect_shape(q, 1).is_empty(): return p
	for d in [0.15, 0.3, 0.5, 0.75, 1.05, 1.4, 1.9, 2.5, 3.2]:
		for i in 12:
			var o: Vector3 = p + Vector3(cos(i * TAU / 12.0), 0, sin(i * TAU / 12.0)) * d; o.y = p.y + ground(o.x, o.z) - ground(p.x, p.z); q.transform.origin = o + up; if sp.intersect_shape(q, 1).is_empty(): return o
	return p
func hereabouts() -> Vector3: return Game.player.global_position if Game.player else Vector3.ZERO
func barn(p: Vector3) -> Vector3: return barn_x * p
func shed(p: Vector3) -> Vector3: return shed_x * p
func _leaves() -> void:
	var ms := {}; var d := _glb("doors")
	for o in d.find_children("*", "MeshInstance3D", true, false): ms[String(o.name)] = o.mesh
	d.free(); var gt := _glb("gate"); for o in gt.find_children("*", "MeshInstance3D", true, false): ms["gate_leaf"] = o.mesh
	gt.free(); things.dm = ms
func _door(par: Node3D, e: Array) -> void:
	var d := Door.new(); par.add_child(d); d.position = e[2]; d.setup(things.dm[e[1]], e[5], e[3], e[4]); doors[e[0]] = d; d.name = "Door_" + e[0]
	var w := d.global_position; if w.x > -5.5 and w.x < 6.2 and w.z > -3.2 and w.z < 4.9 and w.y > -3.0 and w.y < 7.0 and not e[0] in ["front", "rear", "crawl"]:
		for m in d.find_children("*", "MeshInstance3D", true, false): m.visibility_range_end = 18.0   # a door between two rooms can't be seen from across the yard
	if String(e[0]).begins_with("stable"):   # the ones under the overhang are red
		for m in d.find_children("*", "MeshInstance3D", true, false): for i in m.mesh.get_surface_count(): if m.mesh.surface_get_material(i).resource_name in ["barn_white", "barn_wood"]: m.set_surface_override_material(i, Mats.surface("red_door"))
var rear_mode := "bolt"   # bolt: from the inside only. held: something has the handle. open: anybody
func _rear() -> bool:
	var d: Door = doors.rear; if rear_mode == "open" or d.is_open: return false
	var p: Vector3 = d.middle(); Snd.at("locked", p, -2.0); Game.make_noise(p, 6.0, "door")
	if rear_mode == "held": Game.toast.emit("It turns a little, and then it turns back."); once("n215"); return true
	if Game.player.global_position.x < 3.3: Game.toast.emit("Bolted, top and bottom. From the inside."); return true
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
		else: Mats.shadow(m)
	if n.contains("mirror"): _glass(v)
	if n == "ArmChair_01": _soil(v, Color(0.56, 0.50, 0.42))
	if o.get("par", self) == self or not is_loose: put_zone(v, zone_of(b.global_position + Vector3(0, 0.3, 0)))
	if o.has("act"): act_on(b, o.get("prompt", "Use"), o.act)
	elif not is_loose and not o.has("dead"): act_on(b, o.get("prompt", "Search" if n.contains("cabinet") or n.contains("drawer") or n.contains("shelf") or n.contains("Night") or n.contains("desk") else "Touch"), _touch.bind(b, n))
	return b
func _soil(v: Node3D, c: Color) -> void:   # nobody has washed it
	for m in v.find_children("*", "MeshInstance3D", true, false): for i in m.mesh.get_surface_count(): var a: Material = m.mesh.surface_get_material(i); if a is BaseMaterial3D: var b: BaseMaterial3D = a.duplicate(); b.albedo_color = c; m.set_surface_override_material(i, b)
func _glass(v: Node3D) -> void:   # old looking glass: dark, spotted, and it doesn't show the sky
	for m in v.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count(): var a: Material = m.mesh.surface_get_material(i); if a is BaseMaterial3D: var b: BaseMaterial3D = a.duplicate(); b.metallic = minf(b.metallic, 0.15); b.metallic_texture = null; b.roughness = 0.24; b.roughness_texture = null; b.metallic_specular = 0.55; b.albedo_color = Color(0.20, 0.20, 0.21); m.set_surface_override_material(i, b)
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
## Turns a long thing so that it lies along the slope instead of through it.
func settle(b: Node3D, hx: float, hz: float, up := 0.0) -> Node3D:
	var c := b.global_position; var X := b.global_basis.x.normalized(); var Z := b.global_basis.z.normalized(); var q := func(v: Vector3) -> Vector3: return on(v.x, v.z)
	var ax: Vector3 = q.call(c + X * hx) - q.call(c - X * hx); var az: Vector3 = q.call(c + Z * hz) - q.call(c - Z * hz); var y := az.cross(ax).normalized(); az = ax.cross(y).normalized(); var k: Vector3 = b.scale; b.global_basis = Basis(ax.normalized(), y, az); b.scale = k
	var m: Vector3 = (q.call(c + X * hx + Z * hz) + q.call(c - X * hx + Z * hz) + q.call(c + X * hx - Z * hz) + q.call(c - X * hx - Z * hz)) / 4.0; b.global_position = Vector3(c.x, m.y + up, c.z); return b
func hide_spot(n: String, body: CollisionObject3D, eye: Vector3, look: float, out: Vector3, kind := "slats", prompt := "Hide") -> void: hides.append([n, eye, out, look, kind]); body.set_meta("hide", n); act_on(body, prompt, func(): Game.player.hide_in(eye, look, out, kind, n))
func note(pos: Vector3, rot: Vector3, title: String, text: String, flag := "", size := Vector2(0.21, 0.28), par: Node3D = self) -> StaticBody3D:
	var b := StaticBody3D.new(); par.add_child(b); b.position = pos; b.rotation_degrees = rot; b.collision_layer = 2; var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = size; m.mesh = q; var mt := Mats.plain(Color("b9ae90"), 0.95); mt.albedo_texture = Mats.tex("beige_wall_001_d.jpg"); mt.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = mt; b.add_child(m)
	var l := Label3D.new(); l.text = title; l.font = load("res://assets/fonts/hand.ttf") if ResourceLoader.exists("res://assets/fonts/hand.ttf") else null; l.font_size = 40; l.pixel_size = size.x / 420.0; l.modulate = Color("1c1a18"); l.outline_size = 0; l.position = Vector3(0, size.y * 0.32, 0.002); l.double_sided = false; l.width = 380; l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.shaded = true; b.add_child(l)
	for i in 7: boxm(Vector3(size.x * randf_range(0.5, 0.78), 0.0025, 0.0005), Vector3(-size.x * 0.06, size.y * (0.16 - i * 0.075), 0.001), Mats.plain(Color("3a3632")), b)
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(size.x, size.y, 0.03); c.shape = s; b.add_child(c); b.set_meta("prompt", "Read"); b.set_meta("act", func(): Snd.ui("paper", -6.0); if Game.hud: Game.hud.read(title, text); if flag != "": Game.set_flag(flag)); return b
## The front room the way it is: sage walls, pine floor, a turned lamp, orange pillows, a long dark console.
func steel(n: Node) -> void:
	for m in n.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var k: String = m.mesh.surface_get_material(i).resource_name if m.mesh.surface_get_material(i) else ""
			var t: Material = {"torch_steel": Mats.plain(Color(0.33, 0.34, 0.35), 0.32, 0.85), "torch_grip": Mats.plain(Color(0.05, 0.05, 0.052), 0.55, 0.2), "torch_lens": Mats.plain(Color(0.7, 0.68, 0.6), 0.1, 0.4), "torch_red": Mats.plain(Color(0.45, 0.04, 0.03), 0.4)}.get(k); if t: m.set_surface_override_material(i, t)
func box_body(p: Vector3, s: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new(); add_child(b); b.position = p; b.collision_layer = 2; var c := CollisionShape3D.new(); var q := BoxShape3D.new(); q.size = s; c.shape = q; b.add_child(c); return b
func shelf(p: Vector3, yaw: float, s: float, jars := false) -> void:
	var b := prop("steel_frame_shelves_01", p, yaw, {"s": s, "prompt": "Search"}); b.set_meta("noclip", true); if not jars: return
	for r in 4:   # each thing stands on its board, with room either side
		for i in 3: if randf() < 0.72 and (r < 3 or randf() < 0.4): prop(["jars", "jars", "pot_enamel_01", "wicker_basket_01", "book_encyclopedia_set_01"][(r * 3 + i + int(absf(p.x) * 3.0)) % 5], b.to_global(Vector3(-0.29 + i * 0.29, SHELF_Y[r] * s + 0.001, 0.0)), yaw + randf_range(-5, 5), {"s": 0.64 if r < 3 else 0.6})
const SHELF_Y := [1.34, 6.397, 11.46, 16.522]
func hang(p: Vector3) -> void:   # blankets he hung to deaden the room
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(1.08, 1.75); q.orientation = PlaneMesh.FACE_Z; m.mesh = q; var f := fabric("hessian_230", Color("8a7c64"), 1.4); f.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = f; add_child(m); m.position = p - Vector3(0, 0.875, 0); m.rotation_degrees.y = randf_range(-5, 5)
func rug(p: Vector3, s: Vector2, tx := "") -> void:
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = s; m.mesh = q; var f := StandardMaterial3D.new(); f.albedo_texture = Mats.tex("dirty_carpet_d.jpg"); f.albedo_color = Color("7c5a50"); f.normal_enabled = true; f.normal_texture = Mats.tex("dirty_carpet_n.jpg"); f.roughness = 1.0; if tx != "": f.albedo_texture = Mats.tex(tx + "_d.jpg"); f.normal_texture = Mats.tex(tx + "_n.jpg"); f.albedo_color = Color(1.05, 1.0, 0.94) if tx.begins_with("porch") else (Color("b3a995") if tx != "oriental_rug" else Color(1.7, 1.6, 1.45))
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
func dread_ok() -> bool: return not (Game.cine or Snd.still or Snd.talking > 0.0 or Snd.hush > 0.12)
func once(line: String) -> void:
	if Game.chapter == 7: return   # she isn't saying anything any more, until she does
	if Game.flag("said_" + line) or not Game.lines.has(line): return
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
func fuse_box() -> void:
	if power or Game.flag("fuse_in"): Game.toast.emit("It's humming.")
	elif Game.has("fuse"): Game.set_flag("fuse_in")
	elif Game.flag("fusebox"): Game.toast.emit("The main fuse is gone. He kept spares in the spring house.")
	else: Game.set_flag("fusebox")
func take_crank() -> void:
	if Game.chapter > 2: Game.set_flag("crank")
	else: Game.toast.emit("A hand crank, hung up on its own. It doesn't fit anything in here.")
func clock_open() -> void:
	if Game.flag("cellarkey"): return
	if Game.chapter < 2: Snd.at("door_open2", things.clock.global_position + Vector3(0, 1.3, 0), -8.0, 12.0, 1.2); Game.toast.emit("Wound, and not long ago. Something is hanging behind the pendulum."); return
	Game.set_flag("clock")
func take_clock() -> void: Game.give("clock"); things.alarm.queue_free(); Snd.ui("wind_key", -14.0)
func lift_bar() -> void:
	Snd.at("drop_wood_0", things.bar.global_position, 2.0, 30.0, 0.7); Game.make_noise(things.bar.global_position, 11.0, "bar"); things.bar.queue_free()
	for k in ["loftL", "loftR"]: doors[k].lock = ""; doors[k].toggle()
	Game.set_flag("bar")
## Three swings on chains. They move the way a real one does, whoever is pushing.
func push_swing(i: int, v: float) -> void:
	var q: Dictionary = things.swings[i]; q.v += v * (1.0 if q.v >= 0.0 else -1.0); Snd.at("chain", q.n.global_position, -10.0, 20.0, randf_range(0.8, 1.0)); Game.make_noise(q.n.global_position, 5.0, "swing")
func _swing(dt: float) -> void:
	for q in things.swings:
		if absf(q.v) < 0.004 and absf(q.a) < 0.004: continue
		var was: float = q.v; q.v += (-5.3 * sin(q.a) - 0.16 * q.v) * dt; q.a = clampf(q.a + q.v * dt, -1.1, 1.1); q.n.basis = q.b * Basis(Vector3.RIGHT, q.a)
		if was * q.v < 0.0 and absf(q.a) > 0.10 and Game.player and q.n.global_position.distance_to(Game.player.global_position) < 26.0: Snd.at("creak_%d" % (randi() % 6), q.n.global_position, -15.0 + 9.0 * absf(q.a), 24.0, 1.5)
func _cats() -> void:
	cat = load("res://scripts/cat.gd").new(); add_child(cat); cat.setup(Vector3(2.9, HOUSE_Y + 0.012, 0.6), 205.0, "crouch"); put_zone(cat, "ground")
	cat2 = load("res://scripts/cat.gd").new(); add_child(cat2); cat2.grey = true; cat2.setup(things.cottage.transform * Vector3(6.84, 1.035, 1.93), lay.cottage.yaw, "sit")
	grey = load("res://scripts/porchcat.gd").new(); add_child(grey); grey.setup(Vector3(4.50, HOUSE_Y + 0.012, 4.45), -75.0, "crouch"); grey.smear = rooms.smear
func pull(n) -> void: if is_instance_valid(n): n.queue_free()
# ---- lamps
func _lamps() -> void:
	var G := HOUSE_Y; var A := 6.07
	var L := {"living": [Vector3(-5.44, G + 1.19, 4.06), 8.0], "study": [Vector3(-4.0, G + 2.42, -1.2), 5.5], "hall": [Vector3(-0.42, G + 2.42, -0.6), 5.5], "back": [Vector3(3.3, G + 2.42, -0.3), 7.0], "kitchen": [Vector3(5.52, KF + 2.06, -6.6), 7.0], "pantry": [Vector3(7.42, KF + 2.1, -8.9), 3.0], "mud": [Vector3(7.62, KF + 2.0, -2.2), 3.6], "landing": [Vector3(-0.55, UP + 2.2, -1.4), 5.5], "nell": [Vector3(-4.0, UP + 2.2, 3.4), 5.5], "parents": [Vector3(-4.0, UP + 2.2, -1.5), 5.0], "sewing": [Vector3(2.2, UP + 2.2, -1.8), 5.0], "bath": [Vector3(2.1, UP + 2.2, 1.5), 4.0], "spare": [Vector3(5.1, UP + 2.2, -0.3), 5.0],
		"attic": [Vector3(-0.9, A + 1.72, 0.9), 6.5], "cellar": [Vector3(-3.9, CEL + 1.98, 0.35), 6.5], "foot": [Vector3(-1.5, CEL + 1.98, 2.9), 5.0], "listen": [Vector3(3.7, CEL + 1.98, -1.2), 6.0], "porch": [Vector3(-2.8, G + 2.74, 5.87), 8.0], "rear": [Vector3(2.96, KF + 1.80, -5.52), 8.5], "side": [Vector3(7.62, KF + 2.08, -0.72), 5.5], "dog": [wagon_x * Vector3(0.6, 2.05, 0.0), 6.5]}
	var sw := {"living": [Vector3(0.335, G + 1.25, 1.307), 0], "study": [Vector3(-2.267, G + 1.25, -2.28), -90], "hall": [Vector3(0.443, G + 1.25, -1.55), -90], "back": [Vector3(0.757, G + 1.25, -1.55), 90], "kitchen": [Vector3(5.80, KF + 1.25, -3.881), 180], "nell": [Vector3(-2.267, UP + 1.25, 1.96), -90], "parents": [Vector3(-2.267, UP + 1.25, -2.30), -90], "sewing": [Vector3(0.757, UP + 1.25, -1.85), 90], "landing": [Vector3(0.443, UP + 1.25, -1.85), -90], "bath": [Vector3(0.757, UP + 1.25, 1.02), 90], "spare": [Vector3(3.767, UP + 1.25, -1.92), 90], "attic": [Vector3(0.443, UP + 1.25, 4.80), -90], "cellar": [Vector3(-1.183, G + 1.25, -2.18), 90], "listen": [Vector3(0.757, CEL + 1.2, -1.95), 90], "mud": [Vector3(6.811, KF + 1.25, -1.25), 90], "dog": [wagon_x * Vector3(1.22, 1.25, 3.353), 180.0 + lay.wagon.yaw]}
	var also := {"cellar": ["foot"]}
	for k in L:
		var n := Node3D.new(); add_child(n); n.position = L[k][0]; var o := OmniLight3D.new(); o.light_color = Color(1.0, 0.72, 0.42); o.omni_range = L[k][1]; o.light_energy = 2.5 if k == "living" else (1.55 if not k in ["cellar", "listen", "foot", "attic"] else 1.0); o.omni_attenuation = 0.62; o.light_size = 0.0; n.add_child(o); o.visible = false; o.light_volumetric_fog_energy = 0.3; o.shadow_bias = 0.06; o.shadow_normal_bias = 1.2
		var b := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.038; s.height = 0.085; s.radial_segments = 12; s.rings = 6; b.mesh = s; b.material_override = Mats.plain(Color(0.8, 0.78, 0.7), 0.2); n.add_child(b); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var bare: bool = not k in ["living", "rear", "porch", "side"]; if bare: var cord := boxm(Vector3(0.012, 0.30, 0.012), Vector3(0, 0.19, 0), Mats.plain(Color("1a1714")), n); cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var cup := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.018; cm.bottom_radius = 0.024; cm.height = 0.05; cm.radial_segments = 12; cup.mesh = cm; cup.position.y = 0.06; cup.material_override = Mats.plain(Color("14110f"), 0.5); cup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cup.visibility_range_end = 12.0; n.add_child(cup)
		lamps[k] = {"l": o, "b": b, "on": false, "e": o.light_energy, "n": n, "f": 0.0}; if not k in ["porch", "rear", "side", "dog"]: put_zone(b, zone_of(n.global_position))
		if sw.has(k): var w := box_body(sw[k][0], Vector3(0.12, 0.16, 0.12)); w.rotation_degrees.y = sw[k][1]; boxm(Vector3(0.075, 0.115, 0.012), Vector3.ZERO, Mats.plain(Color("cfc8b0"), 0.4), w); boxm(Vector3(0.012, 0.026, 0.022), Vector3(0, 0, 0.008), Mats.plain(Color("e4dcc4"), 0.4), w); w.set_meta("switch", k); act_on(w, "Light switch", func(): flip(k); for x in also.get(k, []): lamps[x].on = lamps[k].on; _lamp(x))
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
	g.free(); var g2 := _glb("garden"); for o in g2.find_children("*", "MeshInstance3D", true, false):   # the pear, and roots that follow the ground
		ms[o.name] = o.mesh; for i in o.mesh.get_surface_count(): o.mesh.surface_set_material(i, Mats.surface(o.mesh.surface_get_material(i).resource_name))
	g2.free(); things.pm = ms; for c in rooms.coats: c.mesh = ms.hung_coat
	var cells := {}; var body := StaticBody3D.new(); add_child(body)
	for t in lay.trees:
		var lo: bool = String(t[3]).ends_with("_lo"); var z := 80.0 if lo else (24.0 if ms.has(t[3] + "_lo") else 34.0); var k := "%s_%d_%d" % [t[3], floori(t[0] / z), floori(t[2] / z)]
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
	var ct: Array = lay.cottonwood; things.tree = Vector3(ct[0], ct[1] + 0.4, ct[2]); multi(ms.cottonwood, [Transform3D(Basis(Vector3.UP, 0.9).scaled(Vector3.ONE * 1.27), Vector3(ct[0], ct[1], ct[2]))], 240.0); multi(ms.cotton_roots, [Transform3D(Basis(), Vector3(ct[0], ct[1], ct[2]))], 90.0); var rs: ConcavePolygonShape3D = ms.cotton_roots.create_trimesh_shape(); var rc := CollisionShape3D.new(); rc.shape = rs; rc.position = Vector3(ct[0], ct[1], ct[2]); body.add_child(rc); _pear(ms, body)
	_trunk(body, things.tree, 1.62); var tb := box_body(things.tree + Vector3(0, 1.5, 0), Vector3(3.6, 3.0, 3.6)); act_on(tb, "Put your ear to it", func(): ear())
	var mp := on(-5.4, 55.2); var mx := [Transform3D(Basis().scaled(Vector3.ONE * 1.05), mp)]; multi(ms.maple, mx, 30.0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; maple = multi(ms.maple_lo, mx, 160.0); maple.visibility_range_begin = 30.0; maple.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; multi(ms.maple_lo, mx, 60.0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; _trunk(body, mp, 0.25)
	var hb := StaticBody3D.new(); add_child(hb); var hx := []
	for h in lay.hedges:
		var a := Vector2(h[0], h[1]); var b := Vector2(h[2], h[3]); var n := maxi(1, roundi(a.distance_to(b))); var yaw := -atan2(b.y - a.y, b.x - a.x); var k := a.distance_to(b) / n; var runs := []; var ends := [a, b].map(func(p): return Transform3D(Basis(Vector3.UP, yaw), on(p.x, p.y, -0.06)))
		for i in n:   # a metre at a time, each one sheared to the slope so that they meet
			var p := a.lerp(b, float(i) / n); var q := a.lerp(b, float(i + 1) / n); var u := on(p.x, p.y); var v := on(q.x, q.y); var flip := -1.0 if i % 2 else 1.0
			runs.append(Transform3D(Basis((v - u) * 1.02 * flip, Vector3.UP, Basis(Vector3.UP, yaw).z * flip), (u + v) * 0.5 - Vector3(0, 0.06, 0)))
		for q in [["yew_run", runs], ["yew_end", ends]]:
			soft.append(multi(ms[q[0]], q[1], 20.0)); var lo := multi(ms[q[0] + "_lo"], q[1], 180.0); lo.visibility_range_begin = 20.0; lo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; trees_far.append(lo)
		var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(a.distance_to(b) + 1.0, 2.2, 1.05); c.shape = s; var mid := (a + b) / 2; c.position = on(mid.x, mid.y, 0.6); c.rotation.y = yaw; hb.add_child(c)
	for q in [[-5.45, 6.25, 0.86, 1.0], [-4.0, 6.22, 0.98, 1.08]]: hx.append(Transform3D(Basis(Vector3.UP, q[0]).scaled(Vector3(q[3], q[2], q[3])), on(q[0], q[1], -0.05)))
	var bw := on(-13.3, 13.5, -0.1); things.mound = Transform3D(Basis(Vector3.UP, 0.35), bw)   # the big one by the spring house, as long as a car
	var mh := multi(ms.yew_mound, [things.mound], 24.0); soft.append(mh); var ml := multi(ms.yew_mound_lo, [things.mound], 200.0); ml.visibility_range_begin = 24.0; ml.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; trees_far.append(ml)
	var bb := StaticBody3D.new(); add_child(bb); var bc := CollisionShape3D.new(); var bs := CapsuleShape3D.new(); bs.radius = 1.72; bs.height = 5.0; bc.shape = bs; bc.transform = things.mound * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.55, 0)); bb.add_child(bc)
	_shrubs(ms); _ivy(ms)
	soft.append(multi(ms.yew_ball, hx, 90.0)); _garden_wall()
	grass = load("res://scripts/grass.gd").new(); add_child(grass); grass.setup(self, ms)
## The low brick wall beside the spring house: eight courses, a white coping, and a pier at the end nearest the hedge.
func _garden_wall() -> void:
	var a := on(-11.3, 20.95); var b := on(-7.25, 20.45); var d := b - a; d.y = 0; var L := d.length(); var yaw := rad_to_deg(-atan2(d.z, d.x)); var top := maxf(a.y, b.y) + 0.50; var bot := minf(a.y, b.y) - 0.35; var w := Node3D.new(); add_child(w); w.position = Vector3((a.x + b.x) * 0.5, 0, (a.z + b.z) * 0.5); w.rotation_degrees.y = yaw
	var br: Material = Mats.surface("brick_wall"); var st: Material = Mats.surface("lime_stone"); var B := StaticBody3D.new(); w.add_child(B); B.collision_layer = 1 | 2
	for q in [[Vector3(L, top - bot, 0.24), Vector3(0, (top + bot) * 0.5, 0), br], [Vector3(0.46, top + 0.24 - bot, 0.46), Vector3(L * 0.5, (top + 0.24 + bot) * 0.5, 0), br], [Vector3(0.58, 0.09, 0.58), Vector3(L * 0.5, top + 0.285, 0), st]]:
		_bricks(q[0], q[1], q[2], w); var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = q[0]; c.shape = s; c.position = q[1]; B.add_child(c)
	for i in 6: var l := L / 6.0; var m := _bricks(Vector3(l - 0.012, 0.07, 0.36), Vector3(-L * 0.5 + l * (i + 0.5) - 0.02, top + 0.035 + 0.004 * (i % 3), 0.006 * (i % 2)), st, w); m.rotation_degrees.y = [0.5, -0.4, 0.2][i % 3]
	act_on(B, "Low wall", func(): Game.toast.emit("Your mother sat here to shell peas. The mortar is soft. Somebody has been working a brick loose from the other side."))
func _bricks(s: Vector3, at_: Vector3, m: Material, par: Node3D) -> MeshInstance3D:   # a box whose texture is in metres, so that the courses are the size of courses
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var h := s * 0.5
	for q in [[Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(0, 0, -1), Vector3(-1, 0, 0)], [Vector3(1, 0, 0), Vector3(0, 0, -1)], [Vector3(-1, 0, 0), Vector3(0, 0, 1)], [Vector3(0, 1, 0), Vector3(1, 0, 0)]]:
		var n: Vector3 = q[0]; var u: Vector3 = q[1]; var v := n.cross(u); var c := n * h; var U := u * absf(u.dot(h)); var V := v * absf(v.dot(h)); var P := [c - U - V, c + U - V, c + U + V, c - U + V]
		for i in [0, 2, 1, 0, 3, 2]: var p: Vector3 = P[i]; t.set_normal(n); t.set_tangent(Plane(u, 1.0)); t.set_uv(Vector2(p.dot(u) + at_.dot(u), -(p.dot(v) + at_.dot(v)))); t.add_vertex(p)
	var o := MeshInstance3D.new(); o.mesh = t.commit(); o.material_override = m; par.add_child(o); o.position = at_; o.visibility_range_end = 120.0; return o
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
func _shrubs(ms: Dictionary) -> void:   # the tall holly between the two flights of steps, low box along the wall, roses, and what blows in under them
	var hol := []; var base := on(-0.42, 6.75, -0.05)
	for q in [[0.0, 1.55, 1.3], [0.62, 1.85, 1.35], [1.25, 1.75, 1.3], [1.85, 1.45, 1.15], [2.35, 0.95, 0.95]]:
		for i in 3: hol.append(Transform3D(Basis(Vector3.UP, i * 2.1 + q[0]).scaled(Vector3(q[1], q[2], q[1])), base + Vector3(cos(i * 2.1) * 0.14, q[0], sin(i * 2.1) * 0.14)))
	var hm := multi(ms.hedge_lo, hol, 70.0); soft.append(hm); var hl: ShaderMaterial = Mats.surface("hedge_leaf").duplicate(); hl.set_shader_parameter("tint", Color(1.15, 1.5, 1.4)); hm.material_override = null
	for i in hm.multimesh.mesh.get_surface_count(): if hm.multimesh.mesh.surface_get_material(i) == Mats.surface("hedge_leaf"): var m2: Mesh = hm.multimesh.mesh.duplicate(); m2.surface_set_material(i, hl); hm.multimesh.mesh = m2
	var b := StaticBody3D.new(); add_child(b); var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 0.70; s.height = 2.8; c.shape = s; c.position = base + Vector3(0, 1.2, 0); b.add_child(c)
	var ro := []; var fl := MultiMesh.new(); fl.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(0.10, 0.10); q.material = Mats.surface("leaf_red"); fl.mesh = q; fl.instance_count = 60; var k := 0
	for p in [on(2.85, 6.30, -0.05), on(-5.55, 7.05, -0.05), on(7.35, 6.15, -0.05)]:
		for i in 5: var a := i * 1.3; ro.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3(0.62, 0.55, 0.62)), p + Vector3(cos(a) * 0.24, 0.25 * (i % 3), sin(a) * 0.24)))
		for i in 20: var a := i * 2.4; fl.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(randf_range(-1.2, -0.2), a, 0)), p + Vector3(cos(a) * randf_range(0.2, 0.5), randf_range(0.45, 1.0), sin(a) * randf_range(0.2, 0.5)))); k += 1
	soft.append(multi(ms.hedge_lo, ro, 60.0)); var fi := MultiMeshInstance3D.new(); fi.multimesh = fl; add_child(fi); fi.visibility_range_end = 40.0
	var li := []; for i in 90: var p := on(randf_range(-1.6, 3.7), randf_range(5.8, 7.1), 0.02); li.append(Transform3D(Basis(Vector3.UP, i * 1.7).scaled(Vector3.ONE * 1.1), p))
	for i in 50: var p2 := Vector3(randf_range(4.2, 6.2), randf_range(0.0, 1.0), 0); li.append(Transform3D(Basis(Vector3.UP, i * 2.3).scaled(Vector3.ONE * randf_range(0.7, 1.1)), Vector3(p2.x, -1.585 + 0.185 * clampi(int((p2.y * 1.02 - 0.16) / 0.27) + 1, 0, 3) * float(p2.y > 0.16), 5.62 + p2.y)))   # blown down the cellar steps
	for i in 300: var a := randf() * TAU; var r := 1.6 + 7.5 * sqrt(randf()); var p := on(things.tree.x + cos(a) * r, things.tree.z + sin(a) * r, 0.015); if not (p.x < 6.9 and p.z < 5.7): li.append(Transform3D(Basis(Vector3.UP, a * 3.0).scaled(Vector3.ONE * randf_range(0.9, 1.6)), p))
	multi(ms.leaf_litter, li, 45.0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
## The pear behind the tree house, on the lane side. Nobody has picked it in years.
func _pear(ms: Dictionary, body: StaticBody3D) -> void:
	var pn := on(-13.55, -2.95); multi(ms.pine, [Transform3D(Basis.IDENTITY, pn)], 260.0); _trunk(body, pn, 0.24)   # hard up against the swings
	var p := on(-16.5, -10.7); things.pear_x = Transform3D(Basis(Vector3.UP, 1.1).scaled(Vector3.ONE * 1.28), p); multi(ms.pear, [things.pear_x], 260.0); _trunk(body, p, 0.34); var R := RandomNumberGenerator.new(); R.seed = 12; var f := CapsuleMesh.new(); f.radius = 0.034; f.height = 0.092; f.radial_segments = 8; f.rings = 3; var m := Mats.plain(Color(0.34, 0.25, 0.10), 0.75); f.material = m; var X := []
	for i in 46: var a := R.randf() * TAU; var r := 0.7 + 3.4 * sqrt(R.randf()); var q := on(p.x + cos(a) * r, p.z + sin(a) * r, 0.018); X.append(Transform3D(Basis(Vector3.UP, R.randf() * TAU) * Basis(Vector3.RIGHT, 1.35 + R.randf() * 0.4).scaled(Vector3.ONE * R.randf_range(0.8, 1.15)), q))
	multi(f, X, 22.0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; act_on(box_body(p + Vector3(0, 1.0, 0), Vector3(0.9, 2.0, 0.9)), "Pear tree", func(): Snd.at("step_leaves_3", p, -6.0); Game.toast.emit("She made pies from these. There's a year of them on the ground, and nothing has eaten one."))
func _ivy(ms: Dictionary) -> void:   # climbs the cottonwood from head height up
	var L := []; var t: Vector3 = things.tree; var k := 1.27
	for i in 460:
		var h := 1.7 + 9.8 * pow(i / 460.0, 0.85); var a := i * 2.399 + sin(h * 2.0); var end := 8.0 + 2.0 * sin(a * 2.0 + 0.8) + 1.4 * sin(a * 5.0); var thin := clampf((end - h) / 2.6, 0.0, 1.0)   # it has got further up some sides than others
		if h > end or randf() > 0.35 + thin or h < 2.3 + 0.7 * sin(a * 3.0) and randf() < 0.6: continue
		var r := lerpf(1.02, 0.72, (h - 1.9) / 8.4) * k; L.append(Transform3D(Basis(Vector3.UP, -a).scaled(Vector3.ONE * randf_range(0.42, 0.76) * (1.0 - 0.35 * (h - 1.9) / 8.4) * (0.45 + 0.55 * thin)), t + Vector3(cos(a) * r, h - 0.4, sin(a) * r)))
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
	for q in [[-3.60, 0], [-2.0, 1]]:
		var p := prop("planter_pot_clay", Vector3(q[0], 0.402, 6.02), 0, {"prompt": "Geraniums", "act": pot.bind(q[1]), "move": 1, "s": 1.1}); var fl := multi(things.pm.hedge_lo, [Transform3D(Basis().scaled(Vector3(0.34, 0.36, 0.34)), Vector3.ZERO)], 40.0); fl.reparent(p); fl.position = Vector3(0, 0.2, 0); things["pot" if q[1] == 1 else "pot0"] = p
		for i in 9: var m := MeshInstance3D.new(); var s := QuadMesh.new(); s.size = Vector2(0.13, 0.13); m.mesh = s; m.material_override = Mats.surface("leaf_red"); m.position = Vector3(sin(i * 2.4) * 0.12, 0.52 + 0.05 * sin(i * 5.0), cos(i * 2.4) * 0.12); m.rotation_degrees = Vector3(-60, i * 40, 0); p.add_child(m)
	things.key = _key(); add_child(things.key); things.key.position = Vector3(-2.0, 0.408, 6.02); things.key.visible = false
	settle(prop("covered_car", on(-9.3, 1.7), 8, {"prompt": "Mom's car", "act": func(): Snd.at("cloth", on(-9.3, 1.7, 0.8), -4.0); Game.toast.emit("He never sold it. The cover is new.")}), 0.75, 1.5, -0.02); prop("tree_stump_01", on(-9.0, 7.0, -0.1), 20, {"s": 0.6}); prop("dead_tree_trunk", on(34.5, 11.0, 0.0), 80)
	for q in [[-55.6, 10.6, 5, 0], [-55.5, 13.1, 9, 0], [-55.7, 15.6, 3, 0], [-58.0, 11.6, 12, 0], [-58.1, 14.2, 6, 0], [-56.7, 11.9, 4, 1.62], [-56.8, 14.4, 7, 1.62]]: prop("hay_round", on(q[0], q[1], -0.05 + q[3]), q[2] - 5)
	# where the pool was
	var pb := box_body(on(lay.pool[0], lay.pool[2], 0.1), Vector3(2.6, 0.3, 2.6)); act_on(pb, "Bare ground", func(): Snd.at("step_gravel_%d" % (randi() % 5), pb.global_position, -6.0, 12.0, 0.7); Game.toast.emit("The pool was here. He drained it in October of 2016. He said it was ringing.") if Game.flag("pool1") else Game.toast.emit("Nothing has come up here in ten years. Not even moss."); Game.set_flag("pool1"))
	# washing line, with washing on it
	var a := on(5.4, -14.3); var b2 := on(12.4, -15.7)
	for p in [a, b2]: boxm(Vector3(0.1, 2.3, 0.1), p + Vector3(0, 1.1, 0), Mats.surface("grey_wood")); boxm(Vector3(0.09, 0.09, 1.1), p + Vector3(0, 2.15, 0), Mats.surface("grey_wood"), self, Vector3(0, rad_to_deg(-atan2(b2.z - a.z, b2.x - a.x)), 0))
	var sh := Shader.new(); sh.code = """shader_type spatial; render_mode cull_disabled; global uniform float wind; global uniform float wind_t; uniform sampler2D weave:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable; uniform vec3 tint:source_color=vec3(0.80,0.79,0.75); uniform vec3 stripe:source_color=vec3(0.80,0.79,0.75); uniform float seed=0.0; varying float fold;
void vertex(){ float k=UV.y; float w=(0.06+wind*0.95)*k*k; float a=wind_t*2.6+VERTEX.x*2.3+VERTEX.y*1.7+seed; float c=wind_t*7.0+VERTEX.x*6.0+seed*2.0;
 float q=VERTEX.x*11.0+seed*5.0+0.9*sin(UV.y*2.4+seed); fold=sin(q)+0.5*sin(q*2.3+1.0); float d=0.018*(0.25+0.9*k); // it hangs in soft pleats from the pegs
 VERTEX.z+=w*(0.55+0.35*sin(a)+0.12*sin(c))+fold*d; VERTEX.y+=w*w*0.35; float dx=w*(0.35*2.3*cos(a)+0.12*6.0*cos(c))+d*11.0*(cos(q)+1.15*cos(q*2.3+1.0)); float dy=-(2.0*(0.06+wind*0.95)*k/1.55)*(0.55+0.35*sin(a)); NORMAL=normalize(vec3(-dx,-dy,1.0)); TANGENT=vec3(1.0,0.0,0.0); BINORMAL=vec3(0.0,1.0,0.0); }
void fragment(){ NORMAL_MAP=texture(weave,UV*vec2(5.0,6.2)).rgb; NORMAL_MAP_DEPTH=0.5; float s=smoothstep(0.30,0.34,abs(fract(UV.x*9.0)-0.5)); float hem=1.0-0.14*smoothstep(0.030,0.026,min(UV.y,1.0-UV.y)); ALBEDO=mix(tint,stripe,s)*hem*(0.94+0.06*fold); ROUGHNESS=0.95; SPECULAR=0.1; BACKLIGHT=ALBEDO*0.62; }"""
	for i in 4:
		var t := 0.17 + i * 0.22; var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(1.25, 1.55); q.orientation = PlaneMesh.FACE_Z; q.subdivide_width = 34; q.subdivide_depth = 18; m.mesh = q; var mt := ShaderMaterial.new(); mt.shader = sh; mt.set_shader_parameter("weave", Mats.tex("hessian_230_n.jpg")); mt.set_shader_parameter("seed", i * 1.7); mt.set_shader_parameter("tint", [Color(0.84, 0.83, 0.79), Color(0.86, 0.85, 0.81), Color(0.84, 0.82, 0.77), Color(0.72, 0.76, 0.80)][i]); mt.set_shader_parameter("stripe", [Color(0.60, 0.68, 0.76), Color(0.86, 0.85, 0.81), Color(0.84, 0.82, 0.77), Color(0.72, 0.76, 0.80)][i]); m.material_override = mt; add_child(m); var p := a.lerp(b2, t); m.position = p + Vector3(0, 2.12 - 0.775, 0); m.rotation.y = -atan2(b2.z - a.z, b2.x - a.x); sheets.append(m)
		# a sheet in its own shadow never lights up from behind, so something just behind it throws the shadow instead
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var dk := MeshInstance3D.new(); var dq := PlaneMesh.new(); dq.size = q.size; dq.orientation = PlaneMesh.FACE_Z; dk.mesh = dq; dk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; m.add_child(dk); dk.position = Vector3(0, 0, -0.16); dk.name = "shade"
	var ln := box_body((a + b2) / 2 + Vector3(0, 1.9, 0), Vector3(7.0, 0.7, 0.5)); ln.rotation.y = -atan2(b2.z - a.z, b2.x - a.x); things.sheets_line = ln; act_on(ln, "Washing line", func(): once("f06")); for o in [-0.45, 0.45]: var dr := Vector3(b2.x - a.x, b2.y - a.y, b2.z - a.z); boxm(Vector3(dr.length(), 0.008, 0.008), (a + b2) / 2 + Vector3(0, 2.18, 0) + Vector3(-dr.z, 0, dr.x).normalized() * o, Mats.plain(Color("8a8a84")), self, Vector3(0, rad_to_deg(-atan2(dr.z, dr.x)), rad_to_deg(asin(dr.y / dr.length()))))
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
	for i in 7: var p := Vector2(-0.95 + i * 0.44, 28.95 + 0.06 * sin(i * 2.0)); boxm(Vector3(randf_range(0.34, 0.5), 0.24, 0.3), on(p.x, p.y, 0.05), Mats.surface("stone_wall"), self, Vector3(randf_range(-4, 4), randf_range(-20, 20), randf_range(-4, 4)))   # a low stone edge in the gap in the evergreens
	var P := func(f: Array, i: int) -> Vector2: return Vector2(f[i][0], f[i][1])
	var small := _gate("lane", P.call(lay.rail[0], -1), P.call(lay.rail[1], 0), Color("6a635a"), 5, 2); act_on(small, "Gate", func(): Snd.at("chain", small.global_position, 0.0); Game.make_noise(small.global_position, 8.0, "chain"); Game.toast.emit("Chained. The padlock is on the other side."))
	var big := _gate("field", P.call(lay.rail[1], -1), P.call(lay.wire[0], 0), Color("6e6a62"), 5, 3); things.gate = big; act_on(big, "Gate", func(): use_gate())
	var post: Vector3 = barn(Vector3(11.27, 0, 6.9)); var rust := _gate("barn", P.call(lay.rail[0], 1), Vector2(post.x, post.z), Color("7d3a2c"), 6, 4); act_on(rust, "Gate", func(): Snd.at("chain", rust.global_position, 0.0, 24.0, 0.9); Game.make_noise(rust.global_position, 8.0, "chain"); Game.toast.emit("Wired shut, and then wired again. It's from before he was afraid of anything."))
	var gp: Vector2 = P.call(lay.rail[1], -1); note(on(gp.x + 0.118, gp.y, 1.2), Vector3(0, 90, 2), "Nell", "They don't mean you harm. They're only standing where it put them.\n\nBut they'd like the company.\n\nKEEP THE LIGHT ON THEM.\nWalk, don't run. Count them. If the count changes, don't stop.\n\nDad", "field_note", Vector2(0.20, 0.27))
func _gate(id: String, a: Vector2, b: Vector2, col := Color("5a554e"), bars := 5, ups := 3) -> AnimatableBody3D:
	var A := on(a.x, a.y); var B := on(b.x, b.y); var wood := fabric("wood_planks_grey", Color("8a8378"), 1.5)
	for p in [A, B]: var pm := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.10; cm.bottom_radius = 0.115; cm.height = 2.1; cm.radial_segments = 9; pm.mesh = cm; pm.material_override = wood; add_child(pm); pm.position = p + Vector3(0, 0.62, 0); pm.visibility_range_end = 90.0
	var d := B - A; var L := d.length(); var u := d / L; var g := AnimatableBody3D.new(); g.sync_to_physics = false; add_child(g); var n := 0.13; g.position = A + u * n + Vector3(0, 0.10, 0); g.rotation.y = -atan2(d.z, d.x); var tilt := asin(clampf(u.y, -1, 1)); L -= n * 2.0; var m: Material = Mats.plain(col, 0.6, 0.35); var xs := []
	for i in bars: xs.append([Vector3(L / 2, 0.06 + i * 1.06 / (bars - 1), 0), Vector3(L, 1, 1), 0])
	for i in ups + 1: xs.append([Vector3(0.025 + (L - 0.05) * i / ups, 0.59, 0), Vector3(1.10, 1, 1), 1])
	var bm := CylinderMesh.new(); bm.top_radius = 0.021; bm.bottom_radius = 0.021; bm.height = 1.0; bm.radial_segments = 7; bm.rings = 1; bm.material = m; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = bm; mm.instance_count = xs.size(); var h := Node3D.new(); g.add_child(h); h.rotation.z = tilt
	for i in xs.size(): mm.set_instance_transform(i, Transform3D((Basis(Vector3.BACK, PI / 2) if xs[i][2] == 0 else Basis()) * Basis().scaled(Vector3(1, xs[i][1].x, 1)), xs[i][0]))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; h.add_child(mi); mi.visibility_range_end = 90.0; for y in [0.15, 0.95]: boxm(Vector3(0.16, 0.05, 0.05), Vector3(-0.06, y, 0), Mats.surface("iron"), h); 
	boxm(Vector3(0.10, 0.03, 0.03), Vector3(L + 0.02, 0.70, 0), Mats.surface("iron"), h); var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(L, 1.5, 0.12); c.shape = s; c.position = Vector3(L / 2, 0.65, 0); h.add_child(c) if false else g.add_child(c); c.rotation.z = tilt; g.collision_layer = 3; g.set_meta("end", B); g.name = "Gate_" + id
	return g
func use_gate() -> void:
	if not Game.flag("gate_ok"): Snd.at("chain", things.gate.global_position, -3.0); Game.toast.emit("There's no reason to go out in the corn."); return
	if Game.flag("gate"): return
	Snd.at("door_open", things.gate.global_position, 0.0, 30.0, 0.7); Game.make_noise(things.gate.global_position, 9.0, "gate"); create_tween().tween_property(things.gate, "rotation_degrees:y", things.gate.rotation_degrees.y + 102.0, 1.8).set_trans(Tween.TRANS_SINE); Game.set_flag("gate")
func _key() -> Node3D:
	var n := Node3D.new(); var m := Mats.surface("brass"); boxm(Vector3(0.05, 0.004, 0.007), Vector3(0.02, 0, 0), m, n); boxm(Vector3(0.007, 0.004, 0.016), Vector3(0.04, 0, 0.008), m, n); var t := MeshInstance3D.new(); var r := TorusMesh.new(); r.inner_radius = 0.008; r.outer_radius = 0.014; t.mesh = r; t.position.x = -0.016; t.material_override = m; n.add_child(t); return n
func pot(i: int) -> void:
	var p: Node3D = things.pot if i == 1 else null
	if i == 0: Snd.at("drop_wood_1", things.pot0.global_position, -10.0, 10.0, 1.4); Game.toast.emit("Just dirt under this one."); return
	if Game.flag("pot"): return
	Snd.at("scrape_1", p.global_position, -10.0); create_tween().tween_property(p, "position", p.position + Vector3(-0.27, 0, 0.05), 0.5).set_trans(Tween.TRANS_SINE); things.key.visible = true; Game.set_flag("pot")
	var b := box_body(things.key.position + Vector3(0, 0.02, 0), Vector3(0.18, 0.12, 0.18)); act_on(b, "Take the key", func(): Game.give("housekey"); Snd.ui("keys", -6.0); things.key.queue_free(); b.queue_free(); Game.set_flag("housekey"))
func use_dish(i: int) -> void:
	if not Game.has("crank"):
		if Game.flag("said_f07"): Game.toast.emit("It needs the crank. That's in the barn loft." if Game.chapter == 3 else "Rusted solid. It would take a crank to turn it.")
		else: once("f07")
		return
	Game.set_flag("dish_try_%d" % i)
## The tape recorder on the desk: two reels that turn whenever something is playing.
func reels(n: Node3D) -> void:
	var tape := Mats.plain(Color("2a1a12"), 0.35); var tin := Mats.plain(Color("a9a69e"), 0.3, 0.7); var m0: Node3D = n.find_children("*", "MeshInstance3D", true, false)[0]
	for q in [[-0.094, 0.050], [0.098, 0.034]]:
		var r := Node3D.new(); m0.add_child(r); r.position = Vector3(q[0], 0.0885, -0.026); reels_.append(r)
		for z in [[q[1], 0.0052, 0.0, tape], [0.0135, 0.010, 0.0, tin]]: var c := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = z[0]; cm.bottom_radius = z[0]; cm.height = z[1]; cm.radial_segments = 32; cm.rings = 1; c.mesh = cm; c.material_override = z[3]; r.add_child(c); c.visibility_range_end = 7.0
		var t := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 0.0575; tm.outer_radius = 0.0625; tm.rings = 40; tm.ring_segments = 6; t.mesh = tm; t.material_override = tin; t.scale.y = 0.5; t.position.y = 0.0042; r.add_child(t); t.visibility_range_end = 7.0
		for k in 3: var b := boxm(Vector3(0.016, 0.0012, 0.049), Vector3(sin(k * TAU / 3.0) * 0.0355, 0.0042, cos(k * TAU / 3.0) * 0.0355), tin, r, Vector3(0, rad_to_deg(k * TAU / 3.0), 0)); b.visibility_range_end = 7.0
func turn_look(i: int, k: float) -> void:   # the film points a dish wherever it likes
	var d: Dictionary = things.dish[i]; d.h.rotation_degrees = Vector3(20.0 * k, d.y0 + 90.0 * k, 0)
func aim_dish(i: int, t: float) -> void:   # 0 is the sky, 1 is the tree
	var d: Dictionary = things.dish[i]; d.t = t; d.done = t >= 1.0; var to: Vector3 = things.tree - d.n.global_position; d.h.rotation_degrees = Vector3(lerpf(0.0, 26.0, t), lerpf(d.y0, rad_to_deg(atan2(to.x, to.z)), smoothstep(0, 1, t)), 0.0)
func turn_dish(i: int, dt: float) -> bool:
	var d: Dictionary = things.dish[i]; if d.done: return true
	d.t = minf(1.0, d.t + dt / 11.0); var to: Vector3 = things.tree - d.n.global_position; d.h.rotation_degrees.y = lerpf(d.y0, rad_to_deg(atan2(to.x, to.z)), smoothstep(0, 1, d.t)); d.h.rotation_degrees.x = lerpf(0.0, 26.0, d.t)
	if d.t >= 1.0: d.done = true
	return d.done
var fog_n := 0
var fog_in := PackedByteArray()
func _fog() -> void:
	fog_in.resize(80)
	fogm = ShaderMaterial.new(); fogm.shader = load("res://shaders/fogcard.gdshader"); fogm.set_shader_parameter("puff", Mats.tex("puff.png")); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(1, 1); q.material = fogm; mm.mesh = q; mm.instance_count = 80; fog = MultiMeshInstance3D.new(); fog.multimesh = mm; fog.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fog.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); add_child(fog)
	for i in 80: fog_pts.append(Vector3(randf_range(-22, 22), randf_range(-0.2, 2.2), randf_range(-22, 22)))
	_apply()
func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	var c := cam.global_position; var id := move_toward(indoor, 1.0 if inside(c) else 0.0, dt * 1.6)
	if id != indoor: indoor = id; _amb()
	if things.has("swings"): _swing(dt)
	if reel_on: for i in 2: reels_[i].rotation.y -= dt * (1.5 if i == 0 else 2.1)
	zone_t -= dt; if zone_t < 0.0 and Game.player: zone_t = 0.25; _zones(c)
	if fog:
		fog.visible = not inside(c) and cur.ca > 0.001
		if fog.visible:
			var w := Vector3(0.86, 0, 0.5) * (0.25 + Snd.wind * 2.4) * dt
			fog_n += 1
			for i in fog.multimesh.visible_instance_count:
				var p := fog_pts[i] + w * (0.6 + (i % 5) * 0.2); p.x = wrapf(p.x - c.x, -22, 22) + c.x; p.z = wrapf(p.z - c.z, -22, 22) + c.z; fog_pts[i] = p; var s := 5.0 + (i % 7) * 1.3; var gy := ground(p.x, p.z) + p.y + 0.6
				if (i + fog_n) % 5 == 0: var sp := space_at(Vector3(p.x, 1.0, p.z)); fog_in[i] = 1 if sp in ["stable", "shed", "crawl", "room", "hall", "closet", "bath", "cellar", "attic", "padded", "cave"] else 0   # a fifth of them a frame. They don't move fast
				if fog_in[i]: gy = -60.0
				fog.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(s, s * 0.62, 1)), Vector3(p.x, gy, p.z)))
	var nl := ""; var nd := 1e9; if power: for k in lamps: if lamps[k].on: var d := c.distance_to(lamps[k].n.global_position); if d < nd: nd = d; nl = k
	for k in lamps:
		var a: Dictionary = lamps[k]; if not (a.on and power): continue
		var d := c.distance_to(a.n.global_position); a.l.visible = d < (13.0 if indoor > 0.5 else 32.0); a.l.shadow_enabled = Game.sets.quality > 0 and d < 6.5 and (k == nl or Game.sets.quality > 1)   # a shadow costs six pictures of the room. One lamp at a time on a phone
		a.f = maxf(0.0, a.f - dt); a.l.light_energy = a.e * ((0.15 if randf() < 0.5 else 1.0) if a.f > 0.0 else (1.0 - 0.75 * Snd.hush + 0.02 * sin(Time.get_ticks_msec() * 0.02)))

func _pairs(d: Dictionary) -> Array: return d.keys().map(func(k): return [k, d[k]])
