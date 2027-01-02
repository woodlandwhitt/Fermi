class_name Homestead
extends Node3D
## The parts of the farm that came from its own photographs: the cottage and its porch light, the lane,
## the dog's run, the buzzards' tree and the yard clutter.
const LAMP := 6.5
var W: Node3D
var cot: Transform3D
var cy := 0.0
var buzz: Buzzards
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
func c(x: float, y: float, z: float) -> Vector3: return cot * Vector3(x, y, z)
func lawn(x: float, z: float, up := 0.0) -> Vector3: var p := c(x, 0, z); return W.on(p.x, p.z, up)
func setup(w: Node3D) -> void:
	W = w; cot = W.things.cottage.transform; cy = W.lay.cottage.yaw
	_porch(); _window(); _lane(); _patio(); _fences(); _kennel(); _snag(); _trees()
func say(t: String) -> Callable: return func(): Game.toast.emit(t)
# ---------------------------------------------------------------- the cottage
func _porch() -> void:
	W.prop("stepladder", c(0.36, 0, 2.84), cy + 6.0, {"prompt": "Ladder", "act": func(): Snd.at("drop_metal_1", c(0.36, 1, 2.8), -14.0, 14.0, 1.2); Game.toast.emit("Set up under a light that isn't there. The bulb is in your father's handwriting: DO NOT.")})
	W.prop("watering_can_metal_01", c(-1.50, 0, 2.60), cy + 70.0, {"s": 1.35}); W.prop("bucket_grey", c(-1.45, 0, 3.18), cy, {"metal": true}); var th0: Node3D = W.prop("tarp_heap", c(-3.35, 0, 3.0), cy, {"prompt": "Tarp", "act": func(): Snd.at("cloth", c(-3.3, 0.4, 3.0), -2.0); Game.toast.emit("Boxes of egg crate foam. Enough for four rooms.")}); th0.scale = Vector3(0.9, 1.6, 0.95)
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
	var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/grass.gdshader"); gm.set_shader_parameter("dry", 1.0); gm.set_shader_parameter("sway", 0.4); gm.set_shader_parameter("far", 90.0); gm.set_shader_parameter("dry_c", Color(0.36, 0.17, 0.10)); gm.set_shader_parameter("tip_c", Color(0.52, 0.34, 0.22)); var gt: Mesh = ms.grass_tall.duplicate(); gt.surface_set_material(0, gm); tall = gt; var xs := []
	for q3 in [[5.8, 2.95, 0.6], [7.1, 3.05, 0.95], [8.9, 3.2, 1.05]]: for i in 34: var a := i * 2.399; var r := 0.36 * sqrt(i / 34.0); xs.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, r * 0.7) * Basis().scaled(Vector3(1.0, 1.55 * q3[2] * randf_range(0.8, 1.15), 1.0)), lawn(q3[0] + cos(a) * r, q3[1] + sin(a) * r, -0.03)))
	W.multi(gt, xs, 90.0)
	var tb: StaticBody3D = W.box_body(c(6.84, 1.4, 2.25), Vector3(0.8, 0.9, 0.1)); tb.rotation_degrees.y = cy; W.act_on(tb, "Look in", func(): Game.toast.emit("Your own breath on the glass. On the inside of it."))
	var th := Node3D.new(); add_child(th); th.position = c(3.0, 2.2, 2.4); Snd.loop_at("hum", th, -15.0, 7.0)
func knock(i: int) -> void:   # something different every time, and then nothing at all
	if knocking: return
	knocking = true; knocks += 1; var dp := c([-0.28, 2.5][i], 1.25, 2.3); var far := c([2.5, -0.28][i], 0.35, 1.9); Game.set_flag("cottage_knock"); var w := func(t: float) -> void: await get_tree().create_timer(t, false).timeout
	if knocks > 5: knocking = false; Snd.at("breath_out", dp - Vector3(0, 0.1, 0), -8.0, 5.0, 0.8) if knocks == 6 else null; Game.toast.emit("You put your hand up, and think better of it."); return
	for k in 3: Snd.at("knock", dp, -1.0, 24.0, 1.05); await w.call(0.36)
	Game.make_noise(dp, 13.0, "knock")
	match knocks:
		1: await w.call(3.4); Game.toast.emit("Nothing.")
		2:   # the same three knocks, from the other door, low down
			await w.call(2.6); for k in 3: Snd.at("knock", far, 1.0, 24.0, 0.68); await w.call(0.36)
			Snd.fear = 0.6; await w.call(1.1); lamp_out = 1.5; Snd.at("switch", lamp.position, -2.0); await w.call(1.8); W.once("n122"); Snd.fear = 0.0
		3:   # the lamp goes out, and the blind lights up
			lamp_out = 6.4; Snd.at("switch", lamp.position, 0.0); Snd.still = true; await w.call(1.7); Snd.at("creak_long", c(3.6, 0.2, 1.7), 0.0, 18.0, 0.7); await w.call(1.3)
			if window_show(3.6, true): Snd.fear = 1.0; await w.call(3.3); Snd.at("knock", c(3.66, 1.5, 2.1), 5.0, 26.0, 0.6)
			Snd.still = false; await w.call(3.0); Snd.fear = 0.0
		4:   # the door opens about an inch
			await w.call(2.2); Snd.at("unlock", dp, 2.0, 16.0, 0.8); await w.call(1.0); Snd.at("door_open2", dp, 0.0, 16.0, 0.7); Snd.fear = 0.8; await w.call(1.9); Snd.at("pickup", dp - Vector3(0, 1.2, 0), 2.0, 12.0, 0.9); await w.call(0.9); Snd.at("door_close", dp, 4.0, 20.0, 1.1); await w.call(0.3); Snd.at("unlock", dp, 2.0, 16.0, 0.75); Game.toast.emit("It opens an inch. Something is set down on the step. It closes."); Snd.fear = 0.0
			var at := c([-0.28, 2.5][i], 0.012, 2.62); var b: StaticBody3D = W.box_body(at + Vector3(0, 0.06, 0), Vector3(0.3, 0.2, 0.3)); W.boxm(Vector3(0.13, 0.004, 0.045), at + Vector3(0, 0.03, 0) - b.position, Mats.plain(Color("1c1a18"), 0.3), b, Vector3(0, 24, 0)); for e in [-1, 1]: W.boxm(Vector3(0.048, 0.03, 0.003), Vector3(e * 0.031, -0.02, 0.0), Mats.plain(Color(0.35, 0.37, 0.38), 0.1, 0.3), b, Vector3(0, 24, 0))
			W.act_on(b, "Your father's glasses", func(): b.queue_free(); Snd.at("glass", at, -14.0, 8.0, 1.5); Game.toast.emit("Your father's glasses. Folded. They're warm."); Game.set_flag("glasses"))
		5:   # all it does is breathe
			await w.call(1.6); Snd.still = true; for k in 3: Snd.at("breath_out", dp + Vector3(0, 0.25, 0), 3.0, 7.0, 0.7); await w.call(1.7)
			Snd.still = false; Game.toast.emit("It's just the other side of the wood. It's as tall as you are.")
	knocking = false
func _window() -> void:   # the third window has a blind, and a light behind it
	pane = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.88, 1.12); pane.mesh = q; pm = ShaderMaterial.new(); pm.shader = Shader.new(); add_child(pane); pane.transform = cot * Transform3D(Basis(), Vector3(3.66, 1.54, 2.112)); pane.visible = false; pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pm.shader.code = """shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; uniform sampler2D who : filter_linear, repeat_disable; uniform float amt=1.0; uniform float row=0.0; uniform float f=0.0; uniform float px=0.0;
void fragment(){ vec2 u=vec2(clamp(UV.x-px,0.004,0.996),clamp(UV.y,0.004,0.996)); float a=floor(f); vec2 g=vec2(3.0,4.0); float m=mix(texture(who,(u+vec2(min(a,2.0),row))/g).r,texture(who,(u+vec2(min(a+1.0,2.0),row))/g).r,f-a); if(UV.x-px<0.0||UV.x-px>1.0) m=1.0;
 float slat=0.86+0.14*smoothstep(0.1,0.5,abs(fract(UV.y*26.0)-0.5)); vec3 w=vec3(1.0,0.60,0.27)*(1.15-0.7*length(UV-vec2(0.35,0.35))); ALBEDO=w*mix(0.045,1.0,smoothstep(0.12,0.88,m))*slat*amt; }"""; pm.set_shader_parameter("who", load("res://assets/tex/blind_people.png")); pane.material_override = pm
	plight = OmniLight3D.new(); plight.light_color = Color(1.0, 0.62, 0.32); plight.omni_range = 5.0; plight.light_energy = 0.0; add_child(plight); plight.position = c(3.66, 1.5, 3.0); plight.visible = false
## Who is behind the blind. Four of them, one each, and then there is nobody.
func window_show(secs: float, close := false) -> bool:
	var left := []; for k in 4: if not "blind_%d" % k in Game.seen: left.append(k)
	if left.is_empty(): return false
	var k: int = left[0] if not close else left.pick_random(); Game.seen.append("blind_%d" % k); show_t = secs; show_len = secs; pane.visible = true; plight.visible = true; pm.set_shader_parameter("row", float(k)); pm.set_shader_parameter("f", 0.0); pm.set_shader_parameter("px", 0.0); return true
# ---------------------------------------------------------------- the lane
func _lane() -> void:
	W.things.truck = W.settle(W.prop("pickup", W.on(-17.75, -4.3, 0.0), -3.0, {"prompt": "Dad's truck", "act": func(): Game.toast.emit("The engine is cold. The driver's seat is pushed all the way back.")}), 0.9, 1.9)
	W.things.suv = W.settle(W.prop("suv", W.on(-11.3, 34.7, 0.0), -88.0, {"prompt": "Your car", "act": func(): Snd.at("locked", W.things.suv.global_position + Vector3.UP, -4.0); Game.toast.emit("Not without him." if Game.chapter < 3 else "The seat has been pushed all the way back.")}), 1.4, 0.8)
	# a pole, and the wires that go to the house, the cottage and off up the lane
	var P0: Vector3 = W.on(-15.0, -15.6); var P1: Vector3 = W.on(-20.5, -50.0); var wood: Material = Mats.surface("old_wood"); var pb := StaticBody3D.new(); add_child(pb); var wires := []
	for p in [P0, P1]:
		var m := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.11; cm.bottom_radius = 0.16; cm.height = 9.4; cm.radial_segments = 10; m.mesh = cm; m.material_override = wood; add_child(m); m.position = p + Vector3(0, 4.3, 0); W._trunk(pb, p, 0.18); W.boxm(Vector3(1.9, 0.11, 0.10), p + Vector3(0, 8.5, 0.12), wood, self, Vector3(0, 7, 0)).visibility_range_end = 160.0
		for x in [-0.85, -0.4, 0.4, 0.85]: W.boxm(Vector3(0.06, 0.14, 0.06), p + Vector3(x, 8.62, 0.12), Mats.plain(Color("5c6b62"), 0.2), self).visibility_range_end = 60.0
	var can := MeshInstance3D.new(); var cy2 := CylinderMesh.new(); cy2.top_radius = 0.2; cy2.bottom_radius = 0.2; cy2.height = 0.75; can.mesh = cy2; can.material_override = Mats.plain(Color("8d9290"), 0.5, 0.4); add_child(can); can.position = P0 + Vector3(0.36, 7.4, 0.1)
	for x in [-0.85, -0.4, 0.4, 0.85]: _wire(wires, P0 + Vector3(x, 8.7, 0.12), P1 + Vector3(x, 8.7, 0.12), 1.5)
	_wire(wires, P0 + Vector3(0.1, 7.2, 0), Vector3(-6.12, 6.35, -0.5), 0.5); _wire(wires, P0 + Vector3(-0.1, 7.2, 0), c(8.7, 2.75, 1.0), 0.5)
	var wm := BoxMesh.new(); wm.size = Vector3(1, 0.018, 0.018); wm.material = Mats.plain(Color("17181a"), 0.7); W.multi(wm, wires, 130.0)
	var pole: StaticBody3D = W.box_body(P0 + Vector3(0, 1.4, 0), Vector3(0.5, 2.6, 0.5)); W.act_on(pole, "Put your hand on it", func(): Snd.at("hum", P0 + Vector3.UP * 1.5, -12.0, 8.0, 0.5); Game.toast.emit("It's humming. The power has been off since Friday."))
	W.prop("pedestal", W.shed_x * Vector3(4.15, -0.05, 1.7), W.lay.shed.yaw, {"dead": 1})
func _wire(L: Array, a: Vector3, b: Vector3, sag: float) -> void:
	var n := 12; var q := a
	for i in n:
		var t := (i + 1.0) / n; var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0); var d := p - q; L.append(Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)) * Basis(Vector3.BACK, asin(d.y / d.length())) * Basis().scaled(Vector3(d.length(), 1, 1)), (p + q) / 2)); q = p
# ---------------------------------------------------------------- the patio
func _patio() -> void:
	var iron := Mats.plain(Color("2b2c2b"), 0.5, 0.4); var cyl := func(r0: float, r1: float, h: float, p: Vector3, m: Material, par: Node3D, seg := 14) -> MeshInstance3D: var n := MeshInstance3D.new(); var c2 := CylinderMesh.new(); c2.bottom_radius = r0; c2.top_radius = r1; c2.height = h; c2.radial_segments = seg; c2.rings = 1; n.mesh = c2; n.material_override = m; par.add_child(n); n.position = p; n.visibility_range_end = 70.0; return n
	for q in [[-2.7, -7.25, true], [-5.9, -6.5, false]]:
		var t := StaticBody3D.new(); add_child(t); t.position = Vector3(q[0], 0.10, q[1]); cyl.call(0.62, 0.62, 0.018, Vector3(0, 0.72, 0), iron, t, 28); cyl.call(0.60, 0.60, 0.05, Vector3(0, 0.69, 0), iron, t, 28); for a in 4: var l: MeshInstance3D = cyl.call(0.014, 0.014, 0.76, Vector3(0.36 * cos(a * PI / 2 + 0.6), 0.35, 0.36 * sin(a * PI / 2 + 0.6)), iron, t, 6); l.rotation = Vector3(0.24 * sin(a * PI / 2 + 0.6), 0, -0.24 * cos(a * PI / 2 + 0.6))
		var c3 := CollisionShape3D.new(); var s3 := CylinderShape3D.new(); s3.radius = 0.60; s3.height = 0.72; c3.shape = s3; c3.position.y = 0.37; t.add_child(c3)
		if q[2]:   # after dark it looks a great deal like somebody standing there
			var cloth: StandardMaterial3D = W.fabric("hessian_230", Color(0.50, 0.43, 0.33), 1.2); cyl.call(0.022, 0.022, 2.42, Vector3(0, 1.21, 0), Mats.surface("old_wood"), t, 8); cyl.call(0.135, 0.105, 0.55, Vector3(0, 1.24, 0), cloth, t, 9); cyl.call(0.105, 0.150, 0.16, Vector3(0, 1.58, 0), cloth, t, 9); cyl.call(0.150, 0.035, 0.66, Vector3(0, 1.98, 0), cloth, t, 9); cyl.call(0.109, 0.109, 0.035, Vector3(0, 1.505, 0), iron, t, 10); cyl.call(0.03, 0.012, 0.10, Vector3(0, 2.44, 0), iron, t, 8)
			for a in 7: var e := a * TAU / 7.0; var f: MeshInstance3D = cyl.call(0.020, 0.010, 0.62, Vector3(0.118 * cos(e), 1.18, 0.118 * sin(e)), cloth, t, 5); f.rotation = Vector3(0.05 * sin(e), 0, -0.05 * cos(e))
			W.act_on(t, "Parasol", func(): Snd.at("cloth", t.global_position + Vector3(0, 1.4, 0), -8.0); Game.toast.emit("Just the parasol. You knew it was the parasol."))
		for a in (3 if q[2] else 2): var e := 0.5 + a * 2.2; W.prop("painted_wooden_chair_02", Vector3(q[0] + 0.98 * cos(e), 0.10, q[1] + 0.98 * sin(e)), rad_to_deg(atan2(-cos(e), -sin(e))) + 8.0 * sin(a * 3.0), {"move": 1})
# ---------------------------------------------------------------- fences and what sits by them
func _fences() -> void:
	_link([[Vector2(-22.3, -13.6), Vector2(-22.5, -8.3)], [Vector2(-22.6, -5.2), Vector2(-22.75, -1.0)]], 1.18)
	W.settle(W.prop("picnic_table", W.on(-26.2, -7.2, -0.02), 24.0, {"prompt": "Picnic table", "act": say("Four places scratched into the wood, one name each. The fourth has been sanded off.")}), 0.7, 0.7); W.settle(W.prop("blue_bench", W.on(-25.0, -11.2, -0.02), -58.0, {"prompt": "Bench", "act": say("Your mother's side is worn lighter.")}), 0.55, 0.25)
	var bush := []; for i in 5: bush.append(Transform3D(Basis(Vector3.UP, i * 1.7).scaled(Vector3(0.95, 1.1 - 0.12 * i, 0.95)), W.on(-24.9 + 0.3 * cos(i * 1.4), 20.9 + 0.25 * sin(i * 1.4), 0.0)))
	for i in 4: bush.append(Transform3D(Basis(Vector3.UP, i * 1.5).scaled(Vector3(1.25, 1.3 - 0.15 * i, 1.25)), W.on(-7.45 + 0.14 * cos(i * 1.57), 5.9 + 0.14 * sin(i * 1.57), 0.0)))   # the round evergreen by the corner of the house
	W.soft.append(W.multi(W.things.pm.hedge_lo, bush, 80.0)); var red := []; for i in 5: red.append(Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3(0.17, 0.15, 0.17)), W.on(-7.0 + 0.2 * cos(i * 1.25), 4.3 + 0.2 * sin(i * 1.25), -0.05)))
	W.multi(W.things.pm.maple, red, 9.0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var rl: MultiMeshInstance3D = W.multi(W.things.pm.maple_lo, red, 60.0); rl.visibility_range_begin = 9.0; rl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
var link_m: StandardMaterial3D
var tall: Mesh
func _link(runs: Array, hi: float) -> StaticBody3D:   # chain link on iron posts
	if link_m == null: link_m = StandardMaterial3D.new(); link_m.albedo_texture = load("res://assets/tex/chainlink.png"); link_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; link_m.alpha_scissor_threshold = 0.35; link_m.cull_mode = BaseMaterial3D.CULL_DISABLED; link_m.roughness = 0.6; link_m.metallic = 0.3; link_m.albedo_color = Color(0.72, 0.74, 0.74); link_m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var iron := Mats.plain(Color("70777a"), 0.45, 0.6); var posts := []; var rails := []; var fb := StaticBody3D.new(); add_child(fb); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_material(link_m); var vr := hi / 0.24
	for f in runs:
		var L: float = f[0].distance_to(f[1]); var n := maxi(1, int(round(L / 2.6)))
		for j in n + 1: var p: Vector2 = f[0].lerp(f[1], float(j) / n); posts.append(Transform3D(Basis().scaled(Vector3(1, (hi + 0.12) / 1.3, 1)), W.on(p.x, p.y, hi * 0.5)))
		for j in n:
			var a: Vector2 = f[0].lerp(f[1], float(j) / n); var b: Vector2 = f[0].lerp(f[1], (j + 1.0) / n); var A: Vector3 = W.on(a.x, a.y, 0.03); var B: Vector3 = W.on(b.x, b.y, 0.03); var u := (B - A).length() / 0.24; var up := Vector3(0, hi, 0); var N := (B - A).cross(up).normalized(); var D := B + up - A - up; rails.append(Transform3D(Basis(Vector3.UP, atan2(-D.z, D.x)) * Basis(Vector3.BACK, asin(D.y / D.length())) * Basis(Vector3.BACK, PI / 2) * Basis().scaled(Vector3(1, D.length(), 1)), (A + B) / 2 + up))
			for v in [[A, 0.0, vr], [B, u, vr], [B + up, u, 0.0], [A, 0.0, vr], [B + up, u, 0.0], [A + up, 0.0, 0.0]]: st.set_normal(N); st.set_uv(Vector2(v[1], v[2])); st.add_vertex(v[0])
		var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(L, 3.0, 0.12); cs.shape = bs; var mid: Vector2 = (f[0] + f[1]) / 2; cs.position = W.on(mid.x, mid.y, 1.0); cs.rotation.y = -atan2(f[1].y - f[0].y, f[1].x - f[0].x); fb.add_child(cs)
	st.generate_tangents(); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); add_child(mi); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 60.0
	var pc := CylinderMesh.new(); pc.top_radius = 0.028; pc.bottom_radius = 0.03; pc.height = 1.3; pc.radial_segments = 7; pc.material = iron; W.multi(pc, posts, 70.0); var rc := CylinderMesh.new(); rc.top_radius = 0.019; rc.bottom_radius = 0.019; rc.height = 1.0; rc.radial_segments = 6; rc.material = iron; W.multi(rc, rails, 60.0)
	W.act_on(fb, "Fence", func(): Snd.at("chain", Game.player.global_position + Vector3.UP, -8.0, 16.0, 1.5); Game.make_noise(Game.player.global_position, 7.0, "chain")); return fb
# ---------------------------------------------------------------- the dog's run, behind the old white shed
const PEN := [Vector2(19.8, 7.4), Vector2(26.0, 7.0), Vector2(27.4, 17.4), Vector2(21.0, 18.1)]
var links: MultiMesh
var slack: PackedVector3Array = []   # how the chain lies
var taut := 0.0                      # 0 on the ground, 1 pulled straight
var hole := Vector3.ZERO             # the mouth of the doghouse
var stake := Vector3.ZERO
func _kennel() -> void:
	var g0 := PEN[0].lerp(PEN[3], 0.34); var g1 := PEN[0].lerp(PEN[3], 0.45); _link([[PEN[0], PEN[1]], [PEN[1], PEN[2]], [PEN[2], PEN[3]], [PEN[3], g1], [g0, PEN[0]]], 1.55)
	var iron := Mats.plain(Color("70777a"), 0.45, 0.6); var gate := Node3D.new(); add_child(gate); gate.position = W.on(g0.x, g0.y, 0.06); gate.rotation.y = -atan2(g1.y - g0.y, g1.x - g0.x) - 1.9   # it hangs open
	var w := g0.distance_to(g1) - 0.06; for q in [[Vector3(w, 0.035, 0.035), Vector3(w / 2, 0.05, 0)], [Vector3(w, 0.035, 0.035), Vector3(w / 2, 1.45, 0)], [Vector3(0.035, 1.43, 0.035), Vector3(0.02, 0.75, 0)], [Vector3(0.035, 1.43, 0.035), Vector3(w - 0.02, 0.75, 0)]]: W.boxm(q[0], q[1], iron, gate).visibility_range_end = 60.0
	var net := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(w, 1.4); net.mesh = qm; var nm: StandardMaterial3D = link_m.duplicate(); nm.uv1_scale = Vector3(w / 0.24, 1.4 / 0.24, 1); net.material_override = nm; gate.add_child(net); net.position = Vector3(w / 2, 0.75, 0); net.visibility_range_end = 50.0; net.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dh: Transform3D = W.things.doghouse.transform; hole = dh * Vector3(0, 0.34, 0.50); stake = W.on(22.1, 10.3, 0.0); W.boxm(Vector3(0.035, 0.5, 0.035), stake + Vector3(0, 0.16, 0), Mats.surface("iron"), self, Vector3(6, 0, -9)).visibility_range_end = 40.0
	var mid := [stake + Vector3(0, 0.05, 0), W.on(21.2, 11.5, 0.02), W.on(22.4, 12.7, 0.02), W.on(23.6, 11.9, 0.02), W.on(23.9, 13.1, 0.02), dh * Vector3(0, 0.0, 0.95), dh * Vector3(0, 0.16, 0.46), dh * Vector3(0, 0.20, 0.05)]; var cv := Curve3D.new()
	for i in 5: mid[i].y = maxf(mid[i].y, W.ground(mid[i].x, mid[i].z) + 0.02)
	for i in 5: var a: Vector3 = mid[maxi(i - 1, 0)]; var b: Vector3 = mid[i + 1]; cv.add_point(mid[i], (a - b) * 0.16, (b - a) * 0.16)
	for p in mid.slice(5): cv.add_point(p)
	var L := cv.get_baked_length(); var n := int(L / 0.036); for i in n + 1: var q: Vector3 = cv.sample_baked(L * i / n); slack.append(Vector3(q.x, W.ground(q.x, q.z) + 0.014, q.z) if q.distance_to(hole) > 0.55 else q)
	var tm := TorusMesh.new(); tm.inner_radius = 0.009; tm.outer_radius = 0.0155; tm.rings = 10; tm.ring_segments = 5; tm.material = Mats.surface("iron"); links = MultiMesh.new(); links.transform_format = MultiMesh.TRANSFORM_3D; links.mesh = tm; links.instance_count = slack.size(); var mi := MultiMeshInstance3D.new(); mi.multimesh = links; add_child(mi); mi.visibility_range_end = 22.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(stake - Vector3(8, 3, 8), Vector3(16, 6, 16)); pull_chain(0.0)
	var bowl: Node3D = W.prop("bucket_grey", W.on(23.0, 14.9), 30.0, {"s": 0.55, "metal": true, "prompt": "Her bowl"}); bowl.name = "bowl"; W.prop("old_tyre", W.on(26.0, 9.6, -0.02), 10.0, {"loose": false, "s": 0.9, "prompt": "Tyre", "act": say("Chewed right through on one side.")})
	var db: StaticBody3D = W.box_body(dh * Vector3(0, 0.45, 0), Vector3(0.95, 0.95, 1.2)); db.rotation_degrees.y = W.lay.doghouse.yaw; db.collision_layer = 3; W.act_on(db, func(): return "Get down and look in", func(): W.story.dread.doghouse() if W.story else null)
	var ms: Dictionary = W.things.pm; var gr := []; for i in 26: var p := PEN[1].lerp(PEN[2], i / 26.0) + Vector2(0.25 * sin(i * 2.0), 0.1); gr.append(Transform3D(Basis(Vector3.UP, i * 2.4).scaled(Vector3(1.1, 1.5 + 0.5 * sin(i * 1.3), 1.1)), W.on(p.x, p.y, -0.03)))
	W.multi(tall, gr, 60.0)
func pull_chain(k: float) -> void:   # from lying about to straight as a rod
	taut = k; var a := slack[0]; var n := slack.size(); var was := a
	for i in n:
		var t := float(i) / (n - 1); var st := a.lerp(hole, t) + Vector3(0, 0.02 * sin(t * PI), 0); var p := slack[i].lerp(st, k); var d := (slack[1].lerp(a.lerp(hole, 1.0 / (n - 1)), k) - p) if i == 0 else p - was; if d.length() < 0.0005: d = Vector3.FORWARD
		was = p; var B := Basis.looking_at(d.normalized(), Vector3.UP if absf(d.normalized().y) < 0.9 else Vector3.RIGHT); links.set_instance_transform(i, Transform3D(B * Basis(Vector3.BACK, PI / 2 * (i % 2)) * Basis().scaled(Vector3(0.72, 1.0, 1.25)), p))
# ---------------------------------------------------------------- trees
func _trees() -> void:
	var ms: Dictionary = W.things.pm; var b := StaticBody3D.new(); add_child(b); var s: Array = W.lay.spruce; var sp := Vector3(s[0], s[1], s[2]); W.things.spruce_x = Transform3D(Basis(Vector3.UP, 1.97), sp); W.multi(ms.spruce, [W.things.spruce_x], 260.0); W._trunk(b, sp, 0.34)
	var l: Array = W.lay.leaner; var lp := Vector3(l[0], l[1], l[2]); var y: Mesh = ms.maple.duplicate(); var lm: ShaderMaterial = Mats.surface("leaf_yellow").duplicate(); lm.set_shader_parameter("tint", Color(0.72, 0.86, 0.42))   # the one beside the spring house, three trunks, all leaning the same way
	for i in y.get_surface_count(): if y.surface_get_material(i) == Mats.surface("leaf_red"): y.surface_set_material(i, lm)
	var xs := []; for q in [[0.30, 0.2, 1.0, 0.0], [0.16, 1.3, 0.88, 0.32]]: xs.append(Transform3D(Basis(Vector3(cos(q[1]), 0, sin(q[1])), q[0]) * Basis(Vector3.UP, q[1] * 3.0) * Basis().scaled(Vector3.ONE * q[2]), lp + Vector3(q[3], -0.1, q[3] * 0.5)))
	W.multi(y, xs, 21.0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var yl: Mesh = ms.maple_lo.duplicate()   # near, the real thing. Far off, and for its shadow, a lighter one of the same shape
	for i in yl.get_surface_count(): if yl.surface_get_material(i) == Mats.surface("leaf_red"): yl.surface_set_material(i, lm)
	var far_: MultiMeshInstance3D = W.multi(yl, xs, 160.0); far_.visibility_range_begin = 21.0; far_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var sh: MultiMeshInstance3D = W.multi(yl, xs, 60.0); sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; W._trunk(b, lp, 0.38)
func _snag() -> void:
	var s: Array = W.lay.snag; var o := Vector3(s[0], s[1], s[2]); var B := Basis(Vector3.UP, 0.6); W.multi(W.things.pm.snag, [Transform3D(B, o)], 260.0); var b := StaticBody3D.new(); add_child(b); W._trunk(b, o, 0.4); var pts := []
	for q in JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/perch.json")): pts.append(o + B * Vector3(q[0], q[1], q[2]))
	buzz = Buzzards.new(); add_child(buzz); buzz.setup(W, pts)
	var t: StaticBody3D = W.box_body(o + Vector3(0, 1.2, 0), Vector3(1.0, 2.4, 1.0)); W.act_on(t, "Dead tree", func(): Game.toast.emit("They shuffle along the branch and look at you. None of them makes a sound. They can't." if buzz.at == "tree" else "Every branch is bare. They've gone somewhere they like better."))
	W.note(o + B * Vector3(0.0, 1.55, 0.42), Vector3(0, rad_to_deg(0.6), -2.0), "The birds", "Buzzards have no voice box. Look it up. They can't so much as croak.\n\nIt has taken every other bird on this place. It has never touched one of them.\n\nThey always know where it is. They look at the worst thing there is and they don't look away.\n\nWatch which way they're facing. By day, watch where they circle.\n\nAnd if they all go up at once, and it wasn't you, then it was something else.\n\nIf they're all facing you, stand very still.", "birds", Vector2(0.24, 0.32))
func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	var p := cam.global_position; var dc := p.distance_to(lamp.position); var day: float = W.cur.get("day", 0.0); var near := dc < 120.0
	if near:
		lamp_out = maxf(0.0, lamp_out - dt); var on_: bool = lamp_out <= 0.0; var k := 1.0 - 0.8 * Snd.hush * clampf(1.6 - dc / 40.0, 0.0, 1.0); if Snd.hush > 0.3 and randf() < 0.12: k *= 0.4
		lamp.visible = on_ and day < 0.9 and dc < 70.0; lamp.light_energy = LAMP * k; spill.visible = lamp.visible and dc < 45.0; spill.light_energy = 3.8 * k; lamp.shadow_enabled = dc < 16.0 and Game.sets.quality > 0; bulb.visible = on_; halo.visible = on_ and day < 0.9; halo.scale = Vector3.ONE * (1.0 + dc * 0.02) * k
		if show_t > 0.0:
			show_t -= dt; var e := show_len - show_t; var a := 1.0 if e > 0.25 else (1.0 if randf() < 0.5 else 0.2); pm.set_shader_parameter("amt", a * (0.75 if show_len < 3.0 else 0.55)); plight.light_energy = 1.1 * a; pm.set_shader_parameter("f", minf(1.999, 1.0 * smoothstep(show_len * 0.28, show_len * 0.36, e) + 1.0 * smoothstep(show_len * 0.58, show_len * 0.64, e)))
			if show_t <= 0.0: pane.visible = false; plight.visible = false
		elif day < 0.5 and Game.player and not Game.cine and not knocking:   # now and then, from a long way off
			next_show -= dt
			if next_show < 0.0 and dc > 13.0 and dc < 62.0: next_show = randf_range(55.0, 120.0) if cam.is_position_in_frustum(pane.global_position) else 2.0; if next_show > 3.0: window_show(5.4)
