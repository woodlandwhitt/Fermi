class_name Mats
## Every surface in the game, by the name the buildings were made with.
static var c := {}
const T := "res://assets/tex/"
const S := {  # texture, scale, tint, roughness, grime, normal, desaturate
	"ext_brick": ["painted_brick", 0.42, "dedfda", 1.0, 0.75, 1.3, 1.0, 0.75], "chimney": ["painted_brick", 0.5, "c4c1b8", 1.0, 0.8, 1.2, 1.0, 0.6],
	"wallpaper": ["beige_wall_001", 0.4, "a9bda9", 1.0, 0.5, 0.5, 0.9], "wallpaper_b": ["decrepit_wallpaper", 0.42, "c0a89e", 1.0, 0.8, 0.8, 0.2], "wallpaper_c": ["decrepit_wallpaper", 0.42, "b8a87c", 1.0, 0.85, 0.8, 0.1],
	"plaster": ["damaged_plaster", 0.4, "c8c0ac", 1.0, 0.8, 0.8, 0.2], "ceiling": ["beige_wall_001", 0.4, "b5b0a3", 1.0, 0.8, 0.6, 0.4], "tilewall": ["beige_wall_001", 0.8, "aebdb6", 0.45, 0.8, 0.5, 0.3],
	"wood_floor": ["plank_flooring_02", 0.42, "d2ae7c", 0.62, 0.4, 0.9, 0.55], "wood_floor_b": ["plank_flooring_02", 0.5, "8b7662", 0.8, 0.7, 1.0, 0.1], "lino": ["old_linoleum_flooring_01", 0.5, "a8a590", 0.7, 0.75, 1.0, 0.1], "threshold": ["dark_wood", 0.8, "8f7a63", 0.8, 0.4, 1.0, 0.0],
	"trim": ["white_planks_clean", 0.7, "cfccc0", 0.75, 0.8, 0.5, 0.3], "soffit": ["white_planks_clean", 0.7, "b7b5aa", 1.0, 0.8, 0.8, 0.3], "panel": ["white_planks_clean", 0.5, "8f9a86", 0.8, 0.8, 0.7, 0.2], "stair": ["dark_wood", 0.8, "7a5a42", 0.6, 0.6, 0.8, 0.0],
	"old_wood": ["weathered_brown_planks", 0.6, "8d7c68", 1.0, 0.8, 1.2, 0.1], "cellar_ceil": ["old_planks_02", 0.5, "6d6052", 1.0, 0.8, 1.2, 0.2], "beam": ["old_planks_02", 0.45, "77685a", 1.0, 0.8, 1.3, 0.2],
	"stone_wall": ["old_stone_wall", 0.45, "a39d92", 0.8, 0.85, 1.5, 0.3], "dirt_floor": ["dirt_floor", 0.45, "7f776b", 0.9, 0.7, 1.2, 0.75], "concrete": ["concrete_floor_damaged_01", 0.4, "96928a", 0.75, 0.75, 1.0, 0.2],
	"roof": ["corrugated_iron_02", 0.6, "9e2a1c", 1.0, 0.3, 1.0, 1.0, 0.7], "awning": ["rusty_painted_metal", 0.6, "a8321e", 0.7, 0.3, 0.6, 0.8, 0.7], "gutter": ["white_planks_clean", 0.5, "c8c8c4", 0.5, 0.4, 0.3, 0.6], "brick_floor": ["brick_pavement_02", 0.7, "a0584a", 0.8, 0.7, 1.3, 0.2], "porch_floor": ["wood_planks_grey", 0.5, "8c9290", 0.9, 0.7, 1.0, 0.2],
	"counter": ["dark_wood", 0.6, "5b5048", 0.45, 0.6, 0.5, 0.2], "soot": ["dirt_floor", 0.8, "15120f", 1.0, 0.5, 1.0, 0.8], "iron": ["rusty_metal_02", 0.9, "4a4440", 0.7, 0.5, 1.0, 0.4], "brass": ["rusty_metal_02", 2.0, "c79a4a", 0.4, 0.2, 0.3, 0.4],
	"clap": ["clap_peel", 0.3125, Color(1.12, 1.12, 1.09), 1.0, 0.45, 1.0, 0.0], "trim_peel": ["clap_peel", 0.9, "e2e1d8", 1.0, 0.5, 0.6, 0.0], "sage": ["clap_peel", 0.45, "a3b0a4", 1.0, 0.5, 0.8, 0.15], "sheet": ["beige_wall_001", 0.5, "a3adb3", 0.6, 0.5, 0.3, 1.0, 0.75], "roof_tin": ["rusty_painted_metal", 0.42, "9a4030", 0.75, 0.3, 0.7, 0.35, 0.35],
	"barn_red": ["white_planks_clean", 0.7, "5a1613", 0.8, 0.4, 0.6, 0.9, 0.5], "red_door": ["white_planks_clean", 0.7, "6b1b16", 0.8, 0.4, 0.6, 0.9, 0.5], "brick_weave": ["brick_weave", 0.625, "b89c92", 0.95, 0.6, 1.0, 0.18], "brick_bond": ["brick_bond", 0.625, "b89c92", 0.95, 0.6, 1.0, 0.18], "flag": ["flagstone", 0.55, "b9b2a4", 1.0, 0.6, 1.0, 0.1], "mossy": ["wood_planks_grey", 0.8, "7a7d62", 1.0, 0.6, 1.2, 0.1], "carpet": ["dirty_carpet", 0.9, "8f8b84", 1.0, 0.6, 0.8, 0.9, 0.85], "beige": ["beige_wall_001", 0.4, "b9a893", 0.9, 0.8, 0.6, 0.35],
	"siding": ["white_planks_clean", 0.35, Color(1.08, 1.07, 1.02), 0.9, 0.5, 0.35, 0.5], "blind": ["beige_wall_001", 0.5, "a89c84", 1.0, 0.3, 0.3, 0.5], "cot_door": ["white_planks_clean", 0.6, "cfcabb", 0.6, 0.5, 0.4, 0.4], "sign_red": ["white_planks_clean", 0.9, "8c1d16", 0.7, 0.4, 0.5, 0.9, 0.5], "sign_star": ["white_planks_clean", 0.9, "d8b030", 0.7, 0.3, 0.4, 0.9], "star_red": ["rusty_painted_metal", 0.9, "8e241b", 0.7, 0.4, 0.5, 0.9, 0.6],
	"post_dark": ["old_planks_02", 0.5, "3b2c22", 1.0, 0.5, 1.0, 0.2], "beadboard": ["white_planks_clean", 0.55, "bdb9ab", 1.0, 0.7, 0.8, 0.3], "cabin": ["weathered_brown_planks", 0.5, "4e4034", 1.0, 0.7, 1.2, 0.2], "lime_stone": ["old_stone_wall", 0.45, Color(1.28, 1.26, 1.20), 0.95, 0.5, 1.6, 0.85], "red_marble": ["beige_wall_001", 1.4, "7a2a20", 0.25, 0.6, 0.3, 0.9],
	"door_paint": ["white_planks_clean", 0.55, "c2bda8", 0.7, 0.4, 0.8, 0.2], "door_red": ["white_planks_clean", 0.55, "7a1812", 0.55, 0.4, 0.7, 0.9], "green_paint": ["rusty_painted_metal", 0.6, "4d5a48", 0.8, 0.4, 1.0, 0.4],
	"white_stone": ["old_stone_wall", 0.45, "d9d9d3", 1.0, 0.55, 1.3, 1.0, 0.72], "barn_board": ["barn_board", 0.5, Color(0.97, 0.97, 0.95), 1.0, 0.42, 0.7, 0.0], "spring_brick": ["spring_brick", 0.208333, Color(1, 1, 1), 1.0, 0.45, 1.0, 0.0], "barn_white": ["weathered_plank_siding", 0.34, "d9d9d2", 1.0, 0.6, 1.2, 0.8, 0.82], "barn_wood": ["wood_planks_grey", 0.4, "8a7a68", 1.0, 0.7, 1.3, 0.1], "barn_floor": ["old_planks_02", 0.4, "8c7c69", 1.0, 0.7, 1.3, 0.1], "grey_wood": ["wood_planks_grey", 0.4, "a5a19a", 1.0, 0.5, 1.2, 0.3], "brick_wall": ["red_brick_03", 0.5, "dd9a72", 1.0, 0.6, 1.3, 0.05]}
static func tex(n: String) -> Texture2D: return load(T + n) if ResourceLoader.exists(T + n) else null
static func surface(n: String) -> Material:
	if c.has(n): return c[n]
	var m: Material
	if n == "glass":
		var g := StandardMaterial3D.new(); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; g.albedo_color = Color(0.05, 0.06, 0.065, 0.32); g.roughness = 0.07; g.metallic_specular = 0.8; g.cull_mode = BaseMaterial3D.CULL_DISABLED; m = g
	elif n == "pane":   # old glass over an empty room
		var g := StandardMaterial3D.new(); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; g.albedo_color = Color(0.02, 0.025, 0.028, 0.5); g.roughness = 0.12; g.metallic_specular = 0.7; g.cull_mode = BaseMaterial3D.CULL_DISABLED; m = g
	elif n == "rubber": m = plain(Color("3c4754"), 0.85)
	elif n == "gate_white": m = plain(Color("d6d6d0"), 0.35, 0.1)
	elif n == "gate_latch": m = plain(Color("7896b0"), 0.4)
	elif n == "gate_red": m = plain(Color("aa281e"), 0.5)
	elif n == "slit":
		var g := StandardMaterial3D.new(); g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; g.albedo_color = Color(0.10, 0.125, 0.17); g.disable_fog = true; m = g
	elif S.has(n):
		var d: Array = S[n]; var s := ShaderMaterial.new(); s.shader = load("res://shaders/surface.gdshader")
		s.set_shader_parameter("albedo_tex", tex(d[0] + "_d.jpg")); s.set_shader_parameter("normal_tex", tex(d[0] + "_n.jpg")); s.set_shader_parameter("arm_tex", tex(d[0] + "_arm.jpg")); s.set_shader_parameter("scale", Vector2(d[1], d[1])); s.set_shader_parameter("tint", Color(d[2])); s.set_shader_parameter("rough_mul", d[3]); s.set_shader_parameter("grime", d[4]); s.set_shader_parameter("normal_amt", d[5]); s.set_shader_parameter("desat", d[6]); s.set_shader_parameter("paint", d[7] if d.size() > 7 else 0.0); m = s
	else: m = plant(n)
	c[n] = m; return m
static func plant(n: String) -> Material:
	if n == "rock": var rk := ShaderMaterial.new(); rk.shader = load("res://shaders/rock.gdshader"); rk.set_shader_parameter("tex", tex("rock_wall_08_d.jpg")); rk.set_shader_parameter("moss", tex("mossy_rock_d.jpg")); rk.set_shader_parameter("tint", Color(1.25, 1.24, 1.2)); return rk
	if n == "cane": var cn := plain(Color(0.17, 0.10, 0.085), 1.0); cn.metallic_specular = 0.0; return cn
	if n.begins_with("bark") or n in ["hedge_core", "corn_stalk"]:
		if n == "corn_stalk" or n == "hedge_core": return _fol(null, Color("6e6142") if n == "corn_stalk" else Color("1c2616"), 0.3, 0.02, true)
		var s := ShaderMaterial.new(); s.shader = load("res://shaders/bark.gdshader"); var t: String = {"bark_big": "bark_willow", "bark_cedar": "pine_bark"}.get(n, "bark_brown_02"); s.set_shader_parameter("tex", tex(t + "_d.jpg")); s.set_shader_parameter("nrm", tex(t + "_n.jpg")); s.set_shader_parameter("tint", {"bark": Color(0.74, 0.72, 0.70), "bark_big": Color(0.72, 0.68, 0.62), "bark_cedar": Color(0.6, 0.45, 0.36), "bark_grey": Color(0.92, 0.94, 0.95)}[n]); return s
	var q: Dictionary = {"twigs": ["twigs", Color(0.95, 0.92, 0.9), 0.30], "leaf_red": ["leaf_red", Color(1, 1, 1), 0.4], "leaf_yellow": ["leaf_yellow", Color(0.85, 0.85, 0.7), 0.4], "leaf_brown": ["leaf_yellow", Color(0.75, 0.52, 0.34), 0.4], "needles": ["needles", Color(1.25, 1.35, 1.2), 0.35], "needles_blue": ["needles", Color(1.45, 1.62, 1.6), 0.42], "hedge_leaf": ["hedge_leaf", Color(1.6, 1.62, 1.45), 0.4], "leaf_ground": ["leaf_ground", Color(0.9, 0.85, 0.8), 0.4], "leaf_tan": ["leaf_tan", Color(1.0, 0.96, 0.9), 0.4], "frond": ["frond", Color(0.9, 0.95, 0.85), 0.4]}
	if q.has(n): var m := _fol(tex(q[n][0] + ".png"), q[n][1], 0.0 if n == "leaf_ground" else 0.35, 0.0 if n == "leaf_ground" else 0.03); m.set_shader_parameter("cut", q[n][2]); return m
	if n == "corn_leaf": var q2 := _fol(null, Color("8f7b52"), 0.32, 0.045, true); q2.set_shader_parameter("back", 0.55); return q2
	return StandardMaterial3D.new()
static func _fol(t: Texture2D, col: Color, sway: float, fl: float, solid := false) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/foliage.gdshader"); m.set_shader_parameter("tex", t); m.set_shader_parameter("tint", col); m.set_shader_parameter("sway", sway); m.set_shader_parameter("flutter", fl); m.set_shader_parameter("solid", solid); return m
static func creature(d: String, n: String, tint := Color.WHITE, rough := 0.42, wet := 0.5, clay := 0.0, detail := 6.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/creature.gdshader"); var p := "res://assets/creatures/tex/"
	m.set_shader_parameter("albedo_tex", load(p + d) if ResourceLoader.exists(p + d) else null); m.set_shader_parameter("normal_tex", load(p + n) if ResourceLoader.exists(p + n) else null); m.set_shader_parameter("detail_n", tex("mud_cracked_dry_03_n.jpg")); m.set_shader_parameter("detail_d", tex("mud_cracked_dry_03_d.jpg"))
	m.set_shader_parameter("tint", tint); m.set_shader_parameter("rough", rough); m.set_shader_parameter("wet", wet); m.set_shader_parameter("clay_amt", clay); m.set_shader_parameter("detail", detail); return m
static var _hair: Shader
static func hair() -> Shader:   # discard, not alpha scissor: the engine's cutout path can go black on some drivers
	if _hair == null: _hair = Shader.new(); _hair.code = "shader_type spatial; render_mode cull_disabled; uniform sampler2D tex : source_color, filter_linear_mipmap; void fragment(){ vec4 t=texture(tex,UV); if(t.a<0.35) discard; ALBEDO=t.rgb*vec3(0.36,0.34,0.31); ROUGHNESS=0.75; SPECULAR=0.35; }"
	return _hair
static func plain(col: Color, rough := 0.7, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = col; m.roughness = rough; m.metallic = metal; return m
static func glow(col: Color, e := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = Color.BLACK; m.emission_enabled = true; m.emission = col; m.emission_energy_multiplier = e; return m
## Swaps placeholder materials on an imported scene for the real ones.
static func dress(n: Node) -> void:
	for o in n.find_children("*", "MeshInstance3D", true, false):
		for i in o.mesh.get_surface_count():
			var m: Material = o.mesh.surface_get_material(i); if m: o.set_surface_override_material(i, surface(m.resource_name))
