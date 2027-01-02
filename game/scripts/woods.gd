class_name Woods
extends Node3D
## The woods behind the house: the old track, the footpath down to it, the fire pit under the big limb, and what has been left out there.
var W: Node
var pit := Vector3.ZERO
var fire: Node3D
var flames: Array = []
var flm: ShaderMaterial
var fl: OmniLight3D
var emb: OmniLight3D
var sparks: CPUParticles3D
var snd: AudioStreamPlayer3D
var burning := 0.0
var burn_goal := 0.0
var lantern: Node3D
var lan_l: OmniLight3D
var lan_g: MeshInstance3D
var lit := true
var chairs: Array = []
var seat := Vector3.ZERO     # the chair somebody will be sitting in
var stand := Vector3.ZERO
var trail: Array = []
var tapes: ShaderMaterial
var trunks := {}
var log_x := 3.0
var seat_up := Vector3.ZERO
var stand_yaw := 0.0
var hooks: Array = []       # where each coat hangs
var smoke_x: Transform3D
func setup(w: Node) -> void:
	W = w; var p: Array = W.lay.pit; pit = W.on(p[0], p[2]); var s: Array = W.lay.stand; stand = W.on(s[0], s[2]); for q in W.lay.trail: trail.append(Vector3(q[0], q[1], q[2]))
	_index(); _under(); _pit(); _limb(); _track(); _stand(); _smoke()
## A point on the track nearest to an x position, moved sideways (positive is away from the house).
func along(x: float, side := 0.0, up := 0.0) -> Vector3:
	var b := near_i(x); var d := dir(b); return W.on(trail[b].x - d.z * -side, trail[b].z + d.x * -side, up)
func dir(i: int) -> Vector3: var a: Vector3 = trail[maxi(i - 1, 0)]; var b: Vector3 = trail[mini(i + 1, trail.size() - 1)]; return Vector3(a.x - b.x, 0, a.z - b.z).normalized()   # points east
func near_i(x: float) -> int:
	var b: int = 0; for i in trail.size() - 1: if absf(trail[i].x - x) < absf(trail[b].x - x): b = i
	return b
func yaw_at(x: float) -> float: var d := dir(near_i(x)); return rad_to_deg(atan2(-d.z, d.x))
## Moves a point out of any tree trunk it has walked into.
func clear_of(p: Vector3, r: float) -> Vector3:
	var c := Vector2i(floori(p.x / 3.0), floori(p.z / 3.0))
	for j in range(c.y - 1, c.y + 2): for i in range(c.x - 1, c.x + 2):
		for q in trunks.get(Vector2i(i, j), []): var d := Vector2(p.x - q.x, p.z - q.z); var m: float = q.y + r; if d.length() < m: d = d.normalized() * m if d.length() > 0.01 else Vector2(m, 0); p.x = q.x + d.x; p.z = q.z + d.y
	return p
func _index() -> void:   # x and z of each trunk, with its radius in y
	for t in W.lay.trees: if not String(t[3]).ends_with("_lo"): var k := Vector2i(floori(t[0] / 3.0), floori(t[2] / 3.0)); if not trunks.has(k): trunks[k] = []
	for t in W.lay.trees: if not String(t[3]).ends_with("_lo"): trunks[Vector2i(floori(t[0] / 3.0), floori(t[2] / 3.0))].append(Vector3(t[0], {"cedar": 0.5, "beech": 0.06, "pole": 0.1}.get(t[3], 0.34) * t[4], t[2]))
	var o: Array = W.lay.over; var ok := Vector2i(floori(o[0] / 3.0), floori(o[2] / 3.0)); if not trunks.has(ok): trunks[ok] = []
	trunks[ok].append(Vector3(o[0], 0.55, o[2]))
func _under() -> void:
	var ms: Dictionary = W.things.pm; var cells := {}; var body := StaticBody3D.new(); add_child(body); var i := 0
	for u in W.lay.under:
		i += 1; var k: String = u[0]; var n: String = k if ms.has(k) else "%s_%d" % [k, i % 2]; var id := "%s_%d_%d" % [n, floori(u[1] / 14.0), floori(u[3] / 14.0)]
		if not cells.has(id): cells[id] = [n, k, []]
		var b := Basis(Vector3.UP, u[5]); if k in ["rock", "ledge"]: b = b * Basis(Vector3.RIGHT, sin(i * 1.7) * 0.18)
		var low: float = maxf(0.0, ms[n].get_aabb().position.y + 0.05) * u[4] if k != "fern" else 0.0   # some of them were grown from a little above their own roots
		cells[id][2].append(Transform3D(b.scaled(Vector3.ONE * u[4]), Vector3(u[1], u[2] - low - (0.02 if k != "fern" else 0.0), u[3])))
		if k in ["ledge", "rock"]: var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = (Vector3(1.6, 0.66, 0.7) if k == "ledge" else Vector3(0.5, 0.6, 0.4)) * u[4]; c.shape = s; c.position = Vector3(u[1], u[2] + 0.02, u[3]); c.rotation.y = u[5]; body.add_child(c)
	for id in cells:
		var q: Array = cells[id]; var m: MultiMeshInstance3D = W.multi(ms[q[0]], q[2], {"fern": 22.0, "sapling": 36.0, "bramble": 32.0, "stick": 26.0, "vine": 90.0, "rock": 70.0, "ledge": 90.0}[q[1]]); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; W.tiny[m] = m.visibility_range_end
		if q[1] in ["vine", "ledge"]: W.soft.append(m)
# ---------------------------------------------------------------- the fire pit
func _pit() -> void:
	W.prop("stone_fire_pit", pit + Vector3(0, -0.05, 0), 24.0, {"prompt": func(): return "Warm your hands" if burning > 0.2 else ("Light it" if can_light() else "Stir the ashes"), "act": stir}); fire = Node3D.new(); add_child(fire); fire.position = pit + Vector3(0, 0.06, 0)
	var ch := Mats.plain(Color(0.022, 0.019, 0.017), 1.0); for q in [[0.34, 12.0, -18.0], [0.30, 130.0, -22.0], [0.36, 250.0, -16.0], [0.22, 70.0, -8.0]]:
		var l := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.035; c.bottom_radius = 0.055; c.height = q[0] * 2.0; c.radial_segments = 8; c.rings = 1; l.mesh = c; l.material_override = ch; fire.add_child(l); l.position = Vector3(cos(deg_to_rad(q[1])) * 0.15, 0.13, -sin(deg_to_rad(q[1])) * 0.15); l.rotation_degrees = Vector3(0, q[1], 90.0 + q[2]); l.visibility_range_end = 40.0
	flm = ShaderMaterial.new(); flm.shader = Shader.new(); flm.shader.code = """shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; uniform float amt = 1.0; varying float sd;
float h(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); } float n(vec2 x){ vec2 i=floor(x),f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void vertex(){ sd = MODEL_MATRIX[3].x*3.7+MODEL_MATRIX[3].z*5.1; } void fragment(){ vec2 u=vec2((UV.x-0.5)*2.0, 1.0-UV.y); float t=TIME*1.25+sd*3.0; float a=0.0; float hot=0.0;
	for(int i=0;i<3;i++){ float k=float(i); float cx=(k-1.0)*0.42+0.10*sin(t*1.3+k*2.1+sd); float hgt=0.62+0.38*n(vec2(k*7.0+sd, t*1.1)); float sway=(n(vec2(u.y*2.2-t*1.9, k*5.0+sd))-0.5)*1.15*u.y; float w=0.34*pow(max(1.0-u.y/hgt,0.0),0.75)*(0.55+0.9*n(vec2(u.y*4.0-t*3.0, k*3.0+sd*2.0))); float d=abs(u.x-cx-sway)/max(w,0.001); float f=smoothstep(1.0,0.15,d)*step(u.y,hgt); a=max(a,f); hot=max(hot,f*smoothstep(0.95,0.05,u.y/hgt)); }
	float lick=n(vec2(u.x*6.0+sd,u.y*5.0-t*4.2)); a*=smoothstep(0.10,0.48,lick+0.42*(1.0-u.y))*smoothstep(0.0,0.06,u.y)*amt; vec3 c=mix(vec3(0.80,0.13,0.015),vec3(1.0,0.58,0.16),smoothstep(0.15,0.8,hot)); ALBEDO=c*a*1.15; }"""
	for i in 4: var f := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.92 - 0.10 * (i % 2), 0.98 - 0.14 * (i % 3)); f.mesh = q; f.material_override = flm; fire.add_child(f); f.rotation_degrees.y = i * 47.0; f.position = Vector3(sin(i * 2.3) * 0.08, 0.46 - 0.05 * (i % 3), cos(i * 2.3) * 0.08); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.visibility_range_end = 90.0; flames.append(f)
	fl = OmniLight3D.new(); fl.light_color = Color(1.0, 0.55, 0.22); fl.omni_range = 14.0; fl.omni_attenuation = 1.1; fl.shadow_enabled = true; fl.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID; fl.light_size = 0.05; fl.position = Vector3(0, 0.75, 0); fl.light_specular = 0.2; fire.add_child(fl)
	emb = OmniLight3D.new(); emb.light_color = Color(1.0, 0.24, 0.06); emb.omni_range = 2.2; emb.light_energy = 0.55; emb.light_specular = 0.0; emb.position = Vector3(0, 0.25, 0); fire.add_child(emb); var g := MeshInstance3D.new(); var pq := PlaneMesh.new(); pq.size = Vector2(0.66, 0.66); g.mesh = pq; g.position.y = 0.055; fire.add_child(g); var gm := ShaderMaterial.new(); gm.shader = Shader.new(); g.visibility_range_end = 60.0; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gm.shader.code = "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, shadows_disabled; float h(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); } float n(vec2 x){ vec2 i=floor(x),f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); } void fragment(){ vec2 u=UV-0.5; float d=smoothstep(0.5,0.12,length(u)); float c=n(UV*9.0)*n(UV*23.0+3.0); float p=0.6+0.4*sin(TIME*0.9+n(UV*6.0)*9.0); ALBEDO=vec3(1.0,0.20,0.03)*smoothstep(0.22,0.55,c)*d*p*1.5; }"; g.material_override = gm
	sparks = CPUParticles3D.new(); sparks.amount = 22; sparks.lifetime = 2.6; sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; sparks.emission_sphere_radius = 0.16; sparks.direction = Vector3.UP; sparks.spread = 16.0; sparks.gravity = Vector3(0.25, 0.9, 0.1); sparks.initial_velocity_min = 0.5; sparks.initial_velocity_max = 1.7; var sq := QuadMesh.new(); sq.size = Vector2(0.014, 0.014); var sm := Mats.glow(Color(1.0, 0.45, 0.12), 5.0); sm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; sq.material = sm; sparks.mesh = sq; sparks.position.y = 0.35; sparks.emitting = false; fire.add_child(sparks)
	# somebody carried the kitchen chairs out here
	for q in [[2.05, 205.0, "painted_wooden_chair_01"], [2.15, 262.0, "painted_wooden_chair_02"], [2.0, 322.0, "painted_wooden_chair_01"]]:
		var a := deg_to_rad(q[1]); var at_: Vector3 = W.on(pit.x + sin(a) * q[0], pit.z + cos(a) * q[0], -0.02); var c: Node3D = W.prop(q[2], at_, 0.0, {"move": 1, "prompt": "Sit", "act": sit.bind(at_, a)}); chairs.append([c, a]); c.rotation_degrees.y = rad_to_deg(atan2(pit.x - at_.x, pit.z - at_.z))
	seat = chairs[0][0].position; var lg: Node3D = W.prop("dead_tree_trunk", W.on(pit.x + 2.35, pit.z + 0.9, -0.06), 62.0, {"s": 0.62, "prompt": "Log", "act": func(): Game.toast.emit("Worn smooth in the middle. Years of one person.")}); lg.name = "log"
	var st: Node3D = W.prop("tree_stump_01", W.on(pit.x + 2.75, pit.z - 1.5, -0.05), 40.0, {"s": 0.75, "prompt": "Stump", "act": func(): Game.toast.emit("Something has been burning its initials into it. They aren't letters.")}); st.name = "stump"; var hh: Node3D = W.prop("hatchet", W.on(pit.x + 2.75, pit.z - 1.5, 0.22), 20.0, {"roll": 62.0, "metal": true}); hh.name = "hatchet"
	W.prop("modified_thermos", W.on(pit.x + 1.72, pit.z + 1.55, 0.0), 30.0, {"prompt": "Dad's thermos", "act": func(): Snd.at("drop_metal_0", pit, -16.0, 10.0, 1.5); Game.toast.emit("Coffee. Still warm.")})
func can_light() -> bool: return Game.flag("ash") and W.cur.day < 0.1 and not Game.flag("ring") and (Game.chapter in [0, 1]) and W.tod != "dusk"
func stir() -> void:
	if can_light() and burning < 0.2: Game.set_flag("ring"); W.story.dread.light_ring(); return
	Snd.at("step_gravel_%d" % (randi() % 5), pit, -4.0, 12.0, 0.8); Game.make_noise(pit, 4.0, "ash")
	if burning > 0.2: Game.toast.emit("It gives no heat at all."); return
	if not Game.flag("ash"):
		Game.set_flag("ash"); Game.toast.emit("Hearing aids. Forty or fifty of them, burned down to the wire."); if Game.lines.has("n130"): W.once("n130")
	else: Game.toast.emit(["Warm on the side facing the trees.", "A key. It doesn't fit anything here.", "Teeth of a zipper. A lot of zippers."].pick_random())
func sit(_p: Vector3, _a: float) -> void: Snd.at("chair", pit, -6.0); Game.toast.emit("You'd have your back to the trees.")
func light_fire(v: float, now := false) -> void:
	burn_goal = v; if now: burning = v
	if v > 0.05 and snd == null: snd = Snd.loop_at("fire", fire, -2.0, 16.0)
## The chairs face the fire. After dark they face the house.
func turn_chairs(at_house: bool) -> void:
	for c in chairs: var p: Vector3 = c[0].position; var t := Vector3(3.2, 0, -4.8) if at_house else pit; c[0].rotation_degrees.y = rad_to_deg(atan2(t.x - p.x, t.z - p.z))
# ---------------------------------------------------------------- the limb over it, and the lantern
func _limb() -> void:
	var o: Array = W.lay.over; var p := Vector3(o[0], o[1] - 0.1, o[2]); W.multi(W.things.pm.overhang, [Transform3D(Basis(), p)], 230.0); var b := StaticBody3D.new(); add_child(b); W._trunk(b, p, 0.52)
	lantern = Node3D.new(); add_child(lantern); lantern.position = Vector3(pit.x + 0.5, W.ground(pit.x, pit.z) + 4.1, pit.z - 0.55); var dk := Mats.plain(Color(0.03, 0.028, 0.026), 0.6, 0.4)
	for i in 17: W.boxm(Vector3(0.012, 0.10, 0.004) if i % 2 else Vector3(0.004, 0.10, 0.012), Vector3(0, -0.05 - i * 0.088, 0), dk, lantern)
	var l: Node3D = load("res://assets/props/Lantern_01.glb").instantiate(); lantern.add_child(l); l.position.y = -1.88; l.scale = Vector3.ONE * 1.15
	lan_g = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.022; s.height = 0.06; s.radial_segments = 8; s.rings = 4; lan_g.mesh = s; lan_g.material_override = Mats.glow(Color(1.0, 0.66, 0.28), 7.0); lan_g.position = Vector3(0, -1.72, 0); lantern.add_child(lan_g)
	lan_l = OmniLight3D.new(); lan_l.light_color = Color(1.0, 0.68, 0.34); lan_l.light_energy = 1.5; lan_l.omni_range = 8.5; lan_l.omni_attenuation = 1.2; lan_l.light_specular = 0.2; lan_l.position = Vector3(0, -1.70, 0); lantern.add_child(lan_l)
	var tb: StaticBody3D = W.box_body(lantern.position + Vector3(0, -1.72, 0), Vector3(0.28, 0.42, 0.28)); tb.collision_layer = 2; W.act_on(tb, func(): return "Put it out" if lit else "Light it", func(): set_lantern(not lit))
func set_lantern(v: bool) -> void: lit = v; lan_l.visible = v; lan_g.visible = v; Snd.at("switch", lantern.position - Vector3(0, 1.7, 0), -10.0, 10.0, 0.7)
# ---------------------------------------------------------------- along the track
func _track() -> void:
	var ms: Dictionary = W.things.pm; var x := 3.0; log_x = x; var p := along(x, 0.0); var y := yaw_at(x) + 90.0 + 12.0; W.multi(ms.fallen, [Transform3D(Basis(Vector3.UP, deg_to_rad(y)), p)], 120.0); var b := StaticBody3D.new(); add_child(b); var bs := Basis(Vector3.UP, deg_to_rad(y))
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.25; s.height = 12.2; c.shape = s; c.transform = Transform3D(bs * Basis(Vector3.FORWARD, PI / 2), p + bs * Vector3(2.0, 1.47, 0)); b.add_child(c); var r := CollisionShape3D.new(); var rs := CylinderShape3D.new(); rs.radius = 1.3; rs.height = 0.8; r.shape = rs; r.transform = Transform3D(bs * Basis(Vector3.FORWARD, PI / 2), p + bs * Vector3(-4.4, 1.2, 0)); b.add_child(r)
	W.prop("wheelchair_01", along(29.0, 0.35), yaw_at(29.0) - 82.0, {"prompt": "Wheelchair", "act": func(): Snd.at("chain", along(29.0), -12.0, 12.0, 1.4); Game.toast.emit("The brakes are on. The blanket is folded. Nobody fell out of this.")})
	for i in 5: var bx := 19.0 - i * 2.4; W.prop("rubber_boots", along(bx, 1.75 if i % 2 else -1.8), yaw_at(bx) + (180.0 if i % 2 else 0.0) + 90.0, {"s": 0.92 + 0.05 * (i % 3), "loose": false, "prompt": "Boots", "act": func(): Snd.at("cloth", W.hereabouts(), -10.0); Game.toast.emit(["Set down side by side, toes toward the house.", "Dry inside. It has rained for a week.", "Different sizes. Different people.", "There's a sock in one, rolled the way you'd roll it for the morning."].pick_random())})
	W.prop("root_cluster_01", along(-58.0, -2.6, -0.1), 30.0, {"dead": 1}) if W.dims.has("root_cluster_01") else null
	# recording tape, strung from trunk to trunk
	tapes = ShaderMaterial.new(); tapes.shader = Shader.new(); tapes.shader.code = "shader_type spatial; render_mode cull_disabled, shadows_disabled; global uniform float wind; global uniform float wind_t; void vertex(){ float u=UV.x; float a=sin(u*3.14159); VERTEX.y += -a*0.22+sin(wind_t*9.0+u*26.0)*0.03*a*(0.3+wind*1.6); VERTEX.z += sin(wind_t*6.0+u*17.0+VERTEX.x)*0.07*a*(0.2+wind*2.0); } void fragment(){ ALBEDO=vec3(0.035,0.022,0.016); ROUGHNESS=0.18; SPECULAR=0.6; }"
	var tr := []; for t in W.lay.trees: if not String(t[3]).ends_with("_lo") and t[3] in ["wood_a", "wood_b", "wood_c", "dead"] and t[2] < -36.0: tr.append(Vector3(t[0], t[1], t[2]))
	var made := 0; for i in tr.size():
		if made > 15: break
		var a: Vector3 = tr[i]; if W.foot(a.x, a.z) > 6.5 and absf(W.track(a.x, a.z)) > 6.5 or a.x > 34.0 or a.x < -44.0: continue
		for j in range(i + 1, tr.size()):
			var e: Vector3 = tr[j]; var d := a.distance_to(e); if d < 3.0 or d > 7.5 or W.foot((a.x + e.x) / 2, (a.z + e.z) / 2) < 1.5 or absf(W.track((a.x + e.x) / 2, (a.z + e.z) / 2)) < 2.6: continue
			_tape(a + Vector3(0, 1.25 + 0.4 * (made % 3), 0), e + Vector3(0, 1.15 + 0.35 * (made % 2), 0)); made += 1; break
func _stand() -> void:   # it faces the track
	var sx := Transform3D(Basis(Vector3.UP, PI), stand)
	for c in W.things.outb.find_children("Stand*", "", true, false): if c.get_parent() == W.things.outb: c.transform = sx
	seat_up = sx * Vector3(0, 3.63, 0.90); stand_yaw = PI
	W.things.tape4 = W.prop("portable_cassette_player", sx * Vector3(0.40, 1.12, 1.33), 270.0, {"pitch": -90.0, "s": 1.25, "prompt": "Tape player", "act": func(): Game.set_flag("play_tape4")}); W.led(sx * Vector3(0.36, 1.27, 1.42))
	var n: StaticBody3D = W.box_body(sx * Vector3(0, 1.3, 1.52), Vector3(0.5, 1.4, 0.1)); n.collision_layer = 2; W.act_on(n, "Climb", func(): Snd.at("creak_big", stand + Vector3(0, 2, -1), -4.0); Game.toast.emit("The third rung is wet. Somebody has just been up it."))
	W.note(sx * Vector3(-0.50, 1.45, 0.02), Vector3(0, 90, -3), "Count", "From up here I can see the back door, the fire and both ends of the track.\n\nMonday, two. Tuesday, four.\n\nToday I stopped counting when one of them looked up.\n\nThey are learning stairs.", "")
func _smoke() -> void:   # the little red brick smokehouse by the big tree
	var ls: Dictionary = W.lay.smoke; smoke_x = Transform3D(Basis(Vector3.UP, deg_to_rad(ls.yaw)), Vector3(ls.x, ls.y, ls.z))
	for c in W.things.outb.find_children("Smoke*", "", true, false): if c.get_parent() == W.things.outb: c.transform = smoke_x
	var d := Node3D.new(); add_child(d); d.transform = smoke_x; W._door(d, ["smoke", "door_cellar", Vector3(-2.15, 0.06, 0.77), 90, -105, Vector3(1.12, 0.92, 1)]); var cm: Mesh = W.things.pm.hung_coat; var fs := [["denim_fabric", Color(0.34, 0.38, 0.46)], ["knitted_fleece", Color(0.62, 0.30, 0.12)], ["hessian_230", Color(0.46, 0.38, 0.27)], ["denim_fabric", Color(0.16, 0.16, 0.15)], ["knitted_fleece", Color(0.20, 0.25, 0.19)], ["rough_linen", Color(0.62, 0.58, 0.24)]]; var i := 0
	for z in [-1.25, 0.0, 1.25]:
		for k in 6:
			var h := Vector3(-1.66 + k * 0.68, 2.0, z); if absf(z) < 0.1 and k in [0, 1, 2]: continue
			if i in [4, 9, 12, 14]: i += 1; continue
			var c := MeshInstance3D.new(); c.mesh = cm; var q: Array = fs[i % 6]; var m: StandardMaterial3D = W.fabric(q[0], q[1], 1.6); m.cull_mode = BaseMaterial3D.CULL_DISABLED; c.material_override = m; d.add_child(c); c.position = h; c.rotation.y = PI / 2 + sin(i * 2.3) * 0.5; c.scale = Vector3(1.0, 1.0 + 0.06 * sin(i * 1.7), 1.15); c.visibility_range_end = 26.0; hooks.append(smoke_x * h); i += 1
	W.note(smoke_x * Vector3(2.06, 1.45, 0.72), Vector3(0, -90, 2), "Lost property", "Hunter, November.\nHunter, November.\nThe Amick boy.\nMeter reader, tag says Gloria.\nHunter.\nMr. Amick, looking for his boy.\n\nThey take their coats off before they go and stand. I don't know why. I hang them up so they'll be dry.\n\nRuth's is at the house.", "coats"); W.put_zone(d, "yard")
	var o := OmniLight3D.new(); o.light_color = Color(0.55, 0.66, 0.9); o.light_energy = 0.35; o.omni_range = 3.4; o.light_specular = 0.0; d.add_child(o); o.position = Vector3(-0.3, 1.7, 0); things_l = o
var things_l: OmniLight3D
func in_smoke(p: Vector3) -> bool: var q: Vector3 = smoke_x.affine_inverse() * p; return absf(q.x) < 2.1 and absf(q.z) < 2.05 and q.y < 3.0 and q.y > -1.0
func _tape(a: Vector3, b: Vector3) -> void:
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(a.distance_to(b), 0.016); q.subdivide_width = 22; q.orientation = PlaneMesh.FACE_Z; m.mesh = q; m.material_override = tapes; add_child(m); m.position = (a + b) / 2; m.basis = Basis.looking_at((b - a).normalized().cross(Vector3.UP), Vector3.UP); m.visibility_range_end = 34.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 0.5
var wob := 0.0
func _process(dt: float) -> void:
	burning = move_toward(burning, burn_goal, dt * 0.35); var t := Time.get_ticks_msec() * 0.001; var k := 0.78 + 0.14 * sin(t * 11.0) + 0.10 * sin(t * 17.3 + 1.0) + 0.08 * sin(t * 29.0); var c := get_viewport().get_camera_3d(); if c == null: return
	var near: bool = c.global_position.distance_to(pit) < 60.0; fire.visible = near; lantern.visible = near
	if near:
		for f in flames: f.visible = burning > 0.02; f.scale = Vector3.ONE * lerpf(0.35, 1.0, burning)
		flm.set_shader_parameter("amt", burning); fl.visible = burning > 0.02; fl.light_energy = 6.6 * burning * k; fl.shadow_enabled = Game.sets.quality > 0 and c.global_position.distance_to(pit) < 13.0; emb.light_energy = 0.35 + 0.25 * sin(t * 0.9) * sin(t * 0.37); sparks.emitting = burning > 0.35
		if snd: snd.volume_db = lerpf(-50.0, -1.0, sqrt(burning))
		wob += dt * (0.8 + Snd.wind); lantern.rotation = Vector3(sin(wob * 1.3) * 0.05 * (0.15 + Snd.wind), 0, sin(wob * 1.7 + 1.0) * 0.07 * (0.15 + Snd.wind)) * (1.0 - Snd.hush)
		if lit: var f2 := 1.0 - 0.10 * sin(t * 13.0) * sin(t * 7.0); lan_l.light_energy = 1.5 * f2 * (1.0 - 0.9 * Snd.hush)
