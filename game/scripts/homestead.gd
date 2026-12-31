class_name Homestead
extends Node3D
## The parts of the farm that came from its own photographs: the cottage and its porch light, the lane,
## the vultures' tree, the yard clutter, and somebody's drone.
const LAMP := 6.5
var W: Node3D
var cot: Transform3D
var cy := 0.0
var vult: Array = []
var spill: OmniLight3D
var bulb: MeshInstance3D
var lamp: OmniLight3D
var halo: MeshInstance3D
var lamp_out := 0.0      # seconds the porch light stays off
var pane: MeshInstance3D
var pm: ShaderMaterial
var plight: OmniLight3D
var show_t := 0.0
var show_len := 0.0
var next_show := 35.0
var knocks := 0
var knocking := false
var drone: StaticBody3D
var dhum: AudioStreamPlayer3D
var dl: Array = []
var hover := Vector3.ZERO
var flying := false
var dt_t := 0.0
func c(x: float, y: float, z: float) -> Vector3: return cot * Vector3(x, y, z)
func lawn(x: float, z: float, up := 0.0) -> Vector3: var p := c(x, 0, z); return W.on(p.x, p.z, up)
func setup(w: Node3D) -> void:
	W = w; cot = W.things.cottage.transform; cy = W.lay.cottage.yaw
	_porch(); _window(); _lane(); _fences(); _snag(); _trees(); _drone()
func say(t: String) -> Callable: return func(): Game.toast.emit(t)
# ---------------------------------------------------------------- the cottage
func _porch() -> void:
	W.prop("stepladder", c(0.36, 0, 2.84), cy + 6.0, {"prompt": "Ladder", "act": func(): Snd.at("drop_metal_1", c(0.36, 1, 2.8), -14.0, 14.0, 1.2); Game.toast.emit("Set up under a light that isn't there. The bulb is in your father's handwriting: DO NOT.")})
	W.prop("watering_can_metal_01", c(-1.92, 0, 2.62), cy + 70.0, {"s": 1.35}); W.prop("bucket_grey", c(-2.2, 0, 3.0), cy, {"metal": true}); var th0: Node3D = W.prop("tarp_heap", c(-3.35, 0, 3.0), cy, {"prompt": "Tarp", "act": func(): Snd.at("cloth", c(-3.3, 0.4, 3.0), -2.0); Game.toast.emit("Boxes of egg crate foam. Enough for four rooms.")}); th0.scale = Vector3(1.0, 1.75, 1.05)
	W.prop("plant_cone", c(3.02, 0, 2.62), cy, {"dead": 1}); W.prop("box_fan", c(3.42, 0, 2.5), cy + 8.0, {"loose": false, "prompt": "Heater", "act": say("Unplugged. The case is warm.")}); W.prop("bucket_grey", c(3.86, 0, 2.72), cy, {"s": 0.8, "metal": true})
	W.boxm(Vector3(0.62, 0.05, 0.2), c(-2.6, 0.62, 2.42), Mats.surface("grey_wood"), W, Vector3(0, cy, 63.0))
	W.note(c(3.36, 1.12, 2.206), Vector3(0, cy, 3.0), "Paper in the window", "It is QUIET in here.\n\nI did every wall. I did the floor. I took the bell out of the telephone.\n\nIf you are reading this the lamp is on. I left it on for you, so you would have something to look at while you knock.\n\nPlease don't knock.\n\nW.", "cottage_note", Vector2(0.15, 0.2))
	# the lamp that is always on: it has its own meter
	lamp = OmniLight3D.new(); lamp.light_color = Color(1.0, 0.80, 0.56); lamp.omni_range = 17.0; lamp.light_energy = LAMP; lamp.omni_attenuation = 0.85; lamp.light_size = 0.03; lamp.light_volumetric_fog_energy = 1.6; add_child(lamp); lamp.position = c(2.96, 1.93, 3.15)
	spill = OmniLight3D.new(); spill.light_color = Color(1.0, 0.80, 0.56); spill.omni_range = 9.5; spill.omni_attenuation = 0.7; spill.light_specular = 0.0; spill.light_volumetric_fog_energy = 0.0; add_child(spill); spill.position = c(0.6, 1.5, 6.6)   # what the wall throws back onto the near side of everything
	bulb = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.075; s.height = 0.2; bulb.mesh = s; add_child(bulb); bulb.position = c(3.03, 1.84, 2.34); bulb.material_override = Mats.glow(Color(1.0, 0.88, 0.70), 7.0); bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.5, 1.5); halo.mesh = q; add_child(halo); halo.position = c(3.03, 1.84, 2.42); halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var hm := ShaderMaterial.new(); hm.shader = Shader.new()
	hm.shader.code = "shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled, fog_disabled; void vertex(){ MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); } void fragment(){ float d=length(UV-0.5)*2.0; float g=pow(max(0.0,1.0-d),3.0); ALBEDO=vec3(1.0,0.84,0.62); ALPHA=g*0.6; }"; halo.material_override = hm
	var rs := StaticBody3D.new(); add_child(rs); rs.transform = cot; var rc := CollisionShape3D.new(); var rb := BoxShape3D.new(); rb.size = Vector3(9.4, 0.1, 1.3); rc.shape = rb; rc.position = Vector3(-0.1, -0.225, 4.72); rc.rotation_degrees.x = 20.0; rs.add_child(rc)   # a lip, so the edge of the slab can be stepped up
	# doors that only knock
	for i in 2: var b: StaticBody3D = W.box_body(c([-0.28, 2.5][i], 1.0, 2.22), Vector3(0.86, 2.0, 0.12)); b.rotation_degrees.y = cy; W.act_on(b, "Knock", knock.bind(i))
	# in front of it
	W.prop("iron_ball", lawn(-4.75, 4.85, -0.03), 40.0, {"s": 1.1, "prompt": "Iron ball", "act": func(): Snd.at("boom", lawn(-3.9, 5.5), -16.0, 20.0, 1.9); Game.toast.emit("Hollow. It rings for much longer than it should.")}); W.prop("old_tyre", lawn(6.25, 3.55, -0.02), cy + 8.0, {"loose": false, "pitch": -24.0, "s": 1.25}); W.prop("dish", c(8.55, 2.36, 2.3), cy + 24.0, {"s": 0.8, "dead": 1})
	var ms: Dictionary = W.things.pm; var bush := []; for i in 6: bush.append(Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3(0.62, 0.62 - 0.08 * (i % 3), 0.62)), lawn(1.4 + 0.24 * cos(i * 1.05), 4.6 + 0.16 * sin(i * 1.05), 0.0)))
	for q2 in [[9.25, 2.9, 1.15]]: for i in 3: bush.append(Transform3D(Basis(Vector3.UP, i * 2.0).scaled(Vector3(q2[2], q2[2] * 0.9, q2[2])), lawn(q2[0] + 0.2 * cos(i * 2.1), q2[1] + 0.2 * sin(i * 2.1), 0.0)))
	W.soft.append(W.multi(ms.hedge_lo, bush, 80.0)); var cb := StaticBody3D.new(); add_child(cb); W._trunk(cb, lawn(1.4, 4.6), 0.25)
	var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/grass.gdshader"); gm.set_shader_parameter("dry", 1.0); gm.set_shader_parameter("sway", 0.4); gm.set_shader_parameter("far", 90.0); gm.set_shader_parameter("dry_c", Color(0.36, 0.17, 0.10)); gm.set_shader_parameter("tip_c", Color(0.52, 0.34, 0.22)); var gt: Mesh = ms.grass_tall.duplicate(); gt.surface_set_material(0, gm); var xs := []
	for q3 in [[5.8, 2.95, 0.6], [7.1, 3.05, 0.95], [8.9, 3.2, 1.05]]: for i in 34: var a := i * 2.399; var r := 0.36 * sqrt(i / 34.0); xs.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, r * 0.7) * Basis().scaled(Vector3(1.0, 1.55 * q3[2] * randf_range(0.8, 1.15), 1.0)), lawn(q3[0] + cos(a) * r, q3[1] + sin(a) * r, -0.03)))
	W.multi(gt, xs, 90.0)
	var tb: StaticBody3D = W.box_body(c(6.84, 1.4, 2.25), Vector3(0.8, 0.9, 0.1)); tb.rotation_degrees.y = cy; W.act_on(tb, "Look in", func(): Game.toast.emit("Your own breath on the glass. On the inside of it."))
	var th := Node3D.new(); add_child(th); th.position = c(3.0, 2.2, 2.4); Snd.loop_at("hum", th, -15.0, 7.0)
func knock(i: int) -> void:
	if knocking: return
	knocking = true; knocks += 1; var dp := c([-0.28, 2.5][i], 1.25, 2.3); var far := c([2.5, -0.28][i], 0.35, 1.9); Game.set_flag("cottage_knock")
	for k in 3: Snd.at("knock", dp, -1.0, 24.0, 1.05); await get_tree().create_timer(0.36, false).timeout
	Game.make_noise(dp, 13.0, "knock")
	match knocks:
		1: await get_tree().create_timer(3.4, false).timeout; Game.toast.emit("Nothing.")
		2:   # the same three knocks, from the other door, low down
			await get_tree().create_timer(2.6, false).timeout; for k in 3: Snd.at("knock", far, 1.0, 24.0, 0.68); await get_tree().create_timer(0.36, false).timeout
			Snd.fear = 0.6; await get_tree().create_timer(1.1, false).timeout; lamp_out = 1.5; Snd.at("switch", lamp.position, -2.0); await get_tree().create_timer(1.8, false).timeout; W.once("n122"); Snd.fear = 0.0
		_:
			lamp_out = 5.6; Snd.at("switch", lamp.position, 0.0); Snd.still = true; await get_tree().create_timer(1.7, false).timeout; Snd.at("creak_long", c(3.6, 0.2, 1.7), 0.0, 18.0, 0.7); await get_tree().create_timer(1.3, false).timeout
			window_show(2.7, true); Snd.fear = 1.0; await get_tree().create_timer(2.6, false).timeout; Snd.at("knock", c(3.66, 1.5, 2.1), 5.0, 26.0, 0.6); Snd.still = false; await get_tree().create_timer(3.0, false).timeout; Snd.fear = 0.0
	knocking = false
func _window() -> void:   # the third window has a blind, and a light behind it
	pane = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.88, 1.12); pane.mesh = q; pm = ShaderMaterial.new(); pm.shader = Shader.new(); add_child(pane); pane.transform = cot * Transform3D(Basis(), Vector3(3.66, 1.54, 2.112)); pane.visible = false; pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pm.shader.code = """shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; uniform float amt=1.0; uniform float px=0.5; uniform float tilt=0.0;
void fragment(){ vec2 p=vec2((UV.x-px)*0.88,(1.0-UV.y)*1.12); vec2 n=p-vec2(0.0,0.66); float s=sin(tilt); float c=cos(tilt); n=vec2(c*n.x+s*n.y,-s*n.x+c*n.y);
 float head=length((n-vec2(0.0,0.19))/vec2(0.088,0.135)); float neck=max(abs(n.x)/0.045,abs(n.y)/0.12); float sh=length((p-vec2(0.0,0.30))/vec2(0.235,0.30)); float body=max(abs(p.x)/0.235,p.y/0.32); float d=min(min(head,neck),min(sh,body));
 float m=smoothstep(0.90,1.16,d); float slat=0.88+0.12*smoothstep(0.1,0.5,abs(fract(UV.y*26.0)-0.5)); vec3 w=vec3(1.0,0.60,0.27)*(1.15-0.7*length(UV-vec2(0.35,0.35))); ALBEDO=w*mix(0.05,1.0,m)*slat*amt; }"""; pane.material_override = pm
	plight = OmniLight3D.new(); plight.light_color = Color(1.0, 0.62, 0.32); plight.omni_range = 5.0; plight.light_energy = 0.0; add_child(plight); plight.position = c(3.66, 1.5, 3.0); plight.visible = false
func window_show(secs: float, close := false) -> void:
	show_t = secs; show_len = secs; pane.visible = true; plight.visible = true; pm.set_shader_parameter("tilt", 0.0); pm.set_shader_parameter("px", 0.5 if close else 0.62)
# ---------------------------------------------------------------- the lane
func _lane() -> void:
	W.things.truck = W.prop("pickup", W.on(-18.7, -10.4, 0.0), -2.0, {"prompt": "Dad's truck", "act": func(): Game.toast.emit("The engine is cold. The driver's seat is pushed all the way back.")})
	W.things.suv = W.prop("suv", W.on(-11.55, 34.0, 0.0), -90.0, {"prompt": "Your car", "act": func(): Snd.at("locked", W.things.suv.global_position + Vector3.UP, -4.0); Game.toast.emit("Not without him." if Game.chapter < 3 else "The seat has been pushed all the way back.")})
	# a pole, and the wires that go to the house, the cottage and off up the lane
	var P0: Vector3 = W.on(-15.4, -8.6); var P1: Vector3 = W.on(-20.5, -50.0); var wood: Material = Mats.surface("old_wood"); var pb := StaticBody3D.new(); add_child(pb); var wires := []
	for p in [P0, P1]:
		var m := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.11; cm.bottom_radius = 0.16; cm.height = 9.4; cm.radial_segments = 10; m.mesh = cm; m.material_override = wood; add_child(m); m.position = p + Vector3(0, 4.3, 0); W._trunk(pb, p, 0.18); W.boxm(Vector3(1.9, 0.11, 0.10), p + Vector3(0, 8.5, 0.12), wood, self, Vector3(0, 7, 0)).visibility_range_end = 160.0
		for x in [-0.85, -0.4, 0.4, 0.85]: W.boxm(Vector3(0.06, 0.14, 0.06), p + Vector3(x, 8.62, 0.12), Mats.plain(Color("5c6b62"), 0.2), self).visibility_range_end = 60.0
	var can := MeshInstance3D.new(); var cy2 := CylinderMesh.new(); cy2.top_radius = 0.2; cy2.bottom_radius = 0.2; cy2.height = 0.75; can.mesh = cy2; can.material_override = Mats.plain(Color("8d9290"), 0.5, 0.4); add_child(can); can.position = P0 + Vector3(0.36, 7.4, 0.1)
	for x in [-0.85, -0.4, 0.4, 0.85]: _wire(wires, P0 + Vector3(x, 8.7, 0.12), P1 + Vector3(x, 8.7, 0.12), 1.5)
	_wire(wires, P0 + Vector3(0.1, 7.2, 0), Vector3(-5.55, 6.9, -1.0), 0.45); _wire(wires, P0 + Vector3(-0.1, 7.2, 0), c(8.7, 2.75, 1.0), 0.5)
	var wm := BoxMesh.new(); wm.size = Vector3(1, 0.018, 0.018); wm.material = Mats.plain(Color("17181a"), 0.7); W.multi(wm, wires, 130.0)
	var pole: StaticBody3D = W.box_body(P0 + Vector3(0, 1.4, 0), Vector3(0.5, 2.6, 0.5)); W.act_on(pole, "Put your hand on it", func(): Snd.at("hum", P0 + Vector3.UP * 1.5, -12.0, 8.0, 0.5); Game.toast.emit("It's humming. The power has been off since Friday."))
	# the treehouse, back in the trees
	for n in W.things.outb.find_children("Treehouse*", "", true, false):
		if n.get_parent() == W.things.outb: n.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(-38.0)), W.on(-9.6, -13.6, 0.0)); W.things.treehouse = n
	var ld: StaticBody3D = W.box_body(W.things.treehouse.transform * Vector3(-0.6, 1.0, 1.75), Vector3(0.9, 1.9, 0.5)); W.act_on(ld, "Treehouse", func(): Snd.at("creak_3", W.things.treehouse.position + Vector3(0, 2.4, 0), 0.0, 20.0, 0.8); Game.toast.emit("Too small for you now. There's fresh foam nailed over the window."))
	W.prop("pedestal", W.shed_x * Vector3(4.15, -0.05, 1.7), W.lay.shed.yaw, {"dead": 1})
func _wire(L: Array, a: Vector3, b: Vector3, sag: float) -> void:
	var n := 12; var q := a
	for i in n:
		var t := (i + 1.0) / n; var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0); var d := p - q; L.append(Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)) * Basis(Vector3.BACK, asin(d.y / d.length())) * Basis().scaled(Vector3(d.length(), 1, 1)), (p + q) / 2)); q = p
# ---------------------------------------------------------------- fences and what sits by them
func _fences() -> void:
	var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/tex/chainlink.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = 0.5; m.metallic = 0.4; m.albedo_color = Color(0.72, 0.74, 0.74); m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var iron := Mats.plain(Color("70777a"), 0.45, 0.6); var posts := []; var rails := []; var fb := StaticBody3D.new(); add_child(fb); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_material(m)
	for f in [[Vector2(-20.3, -13.6), Vector2(-20.7, -8.3)], [Vector2(-20.95, -5.2), Vector2(-21.35, -1.0)]]:
		var L: float = f[0].distance_to(f[1]); var n := int(round(L / 2.6))
		for j in n + 1: var p: Vector2 = f[0].lerp(f[1], float(j) / n); posts.append(Transform3D(Basis(), W.on(p.x, p.y, 0.62)))
		for j in n:
			var a: Vector2 = f[0].lerp(f[1], float(j) / n); var b: Vector2 = f[0].lerp(f[1], (j + 1.0) / n); var A: Vector3 = W.on(a.x, a.y, 0.03); var B: Vector3 = W.on(b.x, b.y, 0.03); var u := (B - A).length() / 0.24; var up := Vector3(0, 1.18, 0); var N := (B - A).cross(up).normalized(); var D := B + up - A - up; rails.append(Transform3D(Basis(Vector3.UP, atan2(-D.z, D.x)) * Basis(Vector3.BACK, asin(D.y / D.length())) * Basis(Vector3.BACK, PI / 2) * Basis().scaled(Vector3(1, D.length(), 1)), (A + B) / 2 + up))
			for v in [[A, 0.0, 5.0], [B, u, 5.0], [B + up, u, 0.0], [A, 0.0, 5.0], [B + up, u, 0.0], [A + up, 0.0, 0.0]]: st.set_normal(N); st.set_uv(Vector2(v[1], v[2])); st.add_vertex(v[0])
		var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(L, 3.0, 0.12); cs.shape = bs; var mid: Vector2 = (f[0] + f[1]) / 2; cs.position = W.on(mid.x, mid.y, 1.0); cs.rotation.y = -atan2(f[1].y - f[0].y, f[1].x - f[0].x); fb.add_child(cs)
	st.generate_tangents(); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); add_child(mi); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 60.0
	var pc := CylinderMesh.new(); pc.top_radius = 0.028; pc.bottom_radius = 0.03; pc.height = 1.3; pc.radial_segments = 7; pc.material = iron; W.multi(pc, posts, 70.0); var rc := CylinderMesh.new(); rc.top_radius = 0.019; rc.bottom_radius = 0.019; rc.height = 1.0; rc.radial_segments = 6; rc.material = iron; W.multi(rc, rails, 60.0)
	W.act_on(fb, "Fence", func(): Snd.at("chain", Game.player.global_position + Vector3.UP, -8.0, 16.0, 1.5); Game.make_noise(Game.player.global_position, 7.0, "chain"))
	W.prop("picnic_table", W.on(-24.6, -7.2, -0.02), 24.0, {"prompt": "Picnic table", "act": say("Four places scratched into the wood, one name each. The fourth has been sanded off.")}); W.prop("blue_bench", W.on(-23.2, -11.2, -0.02), -58.0, {"prompt": "Bench", "act": say("Your mother's side is worn lighter.")})
	W._gate(["pasture", W.on(-25.45, 17.85), rad_to_deg(-atan2(4.0, 0.35)), 3.9, Color("7d3a2c")])
	var bush := []; for i in 5: bush.append(Transform3D(Basis(Vector3.UP, i * 1.7).scaled(Vector3(0.95, 1.1 - 0.12 * i, 0.95)), W.on(-25.0 + 0.3 * cos(i * 1.4), 20.5 + 0.25 * sin(i * 1.4), 0.0)))
	for i in 4: bush.append(Transform3D(Basis(Vector3.UP, i * 1.5).scaled(Vector3(1.25, 1.3 - 0.15 * i, 1.25)), W.on(-6.95 + 0.14 * cos(i * 1.57), 5.7 + 0.14 * sin(i * 1.57), 0.0)))   # the round evergreen by the corner of the house
	W.soft.append(W.multi(W.things.pm.hedge_lo, bush, 80.0)); var red := []; for i in 5: red.append(Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3(0.17, 0.15, 0.17)), W.on(-6.35 + 0.25 * cos(i * 1.25), 4.55 + 0.2 * sin(i * 1.25), -0.05)))
	W.soft.append(W.multi(W.things.pm.maple, red, 60.0))
# ---------------------------------------------------------------- trees
func _trees() -> void:
	var ms: Dictionary = W.things.pm; var b := StaticBody3D.new(); add_child(b); var s: Array = W.lay.spruce; var sp := Vector3(s[0], s[1], s[2]); W.multi(ms.spruce, [Transform3D(Basis(Vector3.UP, 2.214), sp)], 260.0); W._trunk(b, sp, 0.32)
	var l: Array = W.lay.leaner; var lp := Vector3(l[0], l[1], l[2]); var y: Mesh = ms.maple.duplicate(); var lm: ShaderMaterial = Mats.surface("leaf_yellow").duplicate(); lm.set_shader_parameter("tint", Color(0.72, 0.86, 0.42))   # the one beside the brick shed, three trunks, all leaning the same way
	for i in y.get_surface_count(): if y.surface_get_material(i) == Mats.surface("leaf_red"): y.surface_set_material(i, lm)
	var xs := []; for q in [[0.30, 0.2, 1.0, 0.0], [0.16, 1.3, 0.88, 0.32]]: xs.append(Transform3D(Basis(Vector3(cos(q[1]), 0, sin(q[1])), q[0]) * Basis(Vector3.UP, q[1] * 3.0) * Basis().scaled(Vector3.ONE * q[2]), lp + Vector3(q[3], -0.1, q[3] * 0.5)))
	W.multi(y, xs, 160.0); W._trunk(b, lp, 0.38)
func _snag() -> void:
	var s: Array = W.lay.snag; var o := Vector3(s[0], s[1], s[2]); var B := Basis(Vector3.UP, 0.6); W.multi(W.things.pm.snag, [Transform3D(B, o)], 260.0); var b := StaticBody3D.new(); add_child(b); W._trunk(b, o, 0.4); var pts: Array = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/perch.json"))
	for i in pts.size():
		var p: Vector3 = o + B * Vector3(pts[i][0], pts[i][1], pts[i][2]); var v: Node3D = W.prop("vulture", p - Vector3(0, 0.10, 0), randf() * 360.0, {"dead": 1, "s": 1.05}); v.collision_layer = 0; vult.append({"n": v, "t": randf() * 2.0, "y": v.rotation_degrees.y})
		for m in v.find_children("*", "MeshInstance3D", true, false): m.visibility_range_end = 150.0; W.tiny[m] = 150.0
	var t: StaticBody3D = W.box_body(o + Vector3(0, 1.2, 0), Vector3(1.0, 2.4, 1.0)); W.act_on(t, "Dead tree", say("They don't leave. They don't even open their wings."))
func _watch(dt: float) -> void:   # they turn all at once, and it is not always you they turn to
	var h: Node3D = null; if get_tree().current_scene and get_tree().current_scene.get("S"): h = get_tree().current_scene.S.hush
	var hot: bool = h != null and h.visible and h.is_physics_processing(); var tgt: Vector3 = h.global_position if hot else (Game.player.global_position if Game.player else Vector3.ZERO); var d := vult[0].n.global_position.distance_to(tgt) as float
	for v in vult:
		v.t -= dt
		if v.t < 0.0:
			v.t = randf_range(0.25, 0.9) if hot or d < 24.0 else randf_range(1.5, 6.0); var q: Vector3 = tgt - v.n.global_position; var a: float = rad_to_deg(atan2(q.x, q.z)) if hot or d < 45.0 else v.y + randf_range(-50, 50); v.y = v.n.rotation_degrees.y + clampf(wrapf(a - v.n.rotation_degrees.y, -180, 180), -42, 42)
		v.n.rotation_degrees.y = lerpf(v.n.rotation_degrees.y, v.y, 1.0 - exp(-dt * 16.0))
# ---------------------------------------------------------------- somebody's drone
func _drone() -> void:
	hover = W.on(-6.2, 21.2, 2.75); drone = W.prop("drone", W.on(-6.2, 21.2, 0.0), 150.0, {"s": 1.25, "loose": false, "roll": 0.0, "prompt": "Drone", "act": look_drone})
	for q in [[Vector3(-0.17, 0.05, -0.17), Color(1.0, 0.05, 0.02)], [Vector3(0.17, 0.05, -0.17), Color(1.0, 0.05, 0.02)], [Vector3(-0.17, 0.05, 0.17), Color(0.05, 1.0, 0.25)], [Vector3(0.17, 0.05, 0.17), Color(0.05, 1.0, 0.25)]]:
		var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.016; s.height = 0.032; m.mesh = s; m.material_override = Mats.glow(q[1], 9.0); drone.add_child(m); m.position = q[0]; m.visible = false; dl.append(m)
	for q in [[Color(1.0, 0.07, 0.04), 5.5, 2.6, Vector3(0, -0.12, -0.1)], [Color(0.06, 1.0, 0.25), 3.6, 0.9, Vector3(0, 0.12, 0.22)]]: var o := OmniLight3D.new(); o.light_color = q[0]; o.omni_range = q[1]; o.light_energy = q[2]; o.light_volumetric_fog_energy = 2.5; drone.add_child(o); o.position = q[3]; o.visible = false; dl.append(o)
func fly() -> void:
	flying = true; drone.position = hover; drone.collision_layer = 0; for m in dl: m.visible = true
	dhum = Snd.loop_at("drone_air", drone, 3.0, 20.0)
func grounded() -> void:
	flying = false; if is_instance_valid(dhum): dhum.queue_free()
	drone.position = W.on(hover.x, hover.z, 0.02); drone.rotation_degrees = Vector3(-14, 40, 9); drone.collision_layer = 3; for m in dl: m.visible = false
func fall() -> void:   # the sound stops first
	if not flying: return
	var tw := create_tween(); if is_instance_valid(dhum): tw.tween_property(dhum, "volume_db", -70.0, 0.45)
	else: tw.tween_interval(0.1)
	await tw.finished; if not flying: return
	if is_instance_valid(dhum): dhum.queue_free()
	await get_tree().create_timer(0.02 if Game.test else 1.5, false).timeout; flying = false; for m in dl: m.visible = false
	var g: Vector3 = W.on(hover.x, hover.z, 0.02); var t2 := create_tween().set_parallel(true); t2.tween_property(drone, "position", g, 0.72).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t2.tween_property(drone, "rotation_degrees", Vector3(-14, drone.rotation_degrees.y + 130.0, 9), 0.72); await t2.finished; drone.collision_layer = 3; Snd.at("drop_metal_1", g, -7.0, 16.0, 0.75)
func look_drone() -> void:
	Snd.at("pickup", drone.global_position, -6.0)
	if W.things.get("drone_tex") and Game.hud: Game.hud.show_photo(W.things.drone_tex)
	if not Game.flag("drone_seen"): Game.set_flag("drone_seen"); await get_tree().create_timer(0.8, false).timeout; Game.toast.emit("Still warm. That's where you're standing. That isn't you.")
# ---------------------------------------------------------------- every frame
func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	var p := cam.global_position; var dc := p.distance_to(lamp.position); var day: float = W.cur.get("day", 0.0); var near := dc < 120.0
	if near:
		lamp_out = maxf(0.0, lamp_out - dt); var on_: bool = lamp_out <= 0.0; var k := 1.0 - 0.8 * Snd.hush * clampf(1.6 - dc / 40.0, 0.0, 1.0); if Snd.hush > 0.3 and randf() < 0.12: k *= 0.4
		lamp.visible = on_ and day < 0.9 and dc < 70.0; lamp.light_energy = LAMP * k; spill.visible = lamp.visible and dc < 45.0; spill.light_energy = 3.8 * k; lamp.shadow_enabled = dc < 16.0 and Game.sets.quality > 0; bulb.visible = on_; halo.visible = on_ and day < 0.9; halo.scale = Vector3.ONE * (1.0 + dc * 0.02) * k
		if show_t > 0.0:
			show_t -= dt; var e := show_len - show_t; var a := 1.0 if e > 0.25 else (1.0 if randf() < 0.5 else 0.2); pm.set_shader_parameter("amt", a * (0.75 if show_len < 3.0 else 0.55)); plight.light_energy = 1.1 * a; pm.set_shader_parameter("tilt", 0.62 * smoothstep(show_len * 0.42, show_len * 0.72, e))
			if show_t <= 0.0: pane.visible = false; plight.visible = false
		elif day < 0.5 and Game.player and not Game.cine and not knocking:   # now and then, from a long way off
			next_show -= dt
			if next_show < 0.0 and dc > 13.0 and dc < 62.0: next_show = randf_range(55.0, 120.0) if cam.is_position_in_frustum(pane.global_position) else 2.0; if next_show > 3.0: window_show(4.6)
	if vult.size() and p.distance_to(vult[0].n.global_position) < 120.0: _watch(dt)
	if flying:
		dt_t += dt; var to := p - drone.position; drone.position = hover + Vector3(sin(dt_t * 0.7) * 0.16, sin(dt_t * 1.1) * 0.10, cos(dt_t * 0.53) * 0.16); drone.rotation_degrees = Vector3(sin(dt_t * 1.7) * 2.0, lerp_angle(drone.rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-dt * 0.9)) * 57.29578, sin(dt_t * 1.3) * 2.0); for i in 6: dl[i].visible = fmod(dt_t, 1.1) < 0.9 or i in [2, 3, 5]
