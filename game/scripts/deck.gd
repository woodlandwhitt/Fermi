class_name Deck
extends Node3D
## Nell's field recorder, hanging on its strap. There is a lamp behind the needle, and down here it is the only light there is.
## It is as bright as what it can hear.
var on := false
var worn := true
var glow := 0.0
var full := 0.0           # the whole cave is singing
var back := 0.0           # held against her chest: something is too close to hold it out in front of her
var lamp: OmniLight3D
var near: OmniLight3D     # on the case itself
var needle: Node3D
var face: StandardMaterial3D
var level := 0.0          # what the needle says: below nothing, when it is close
var drop := 0.0           # held lower, out of the way
var body: Node3D         # the thing itself, without its light
func _ready() -> void:
	body = Node3D.new(); add_child(body)
	position = Vector3(-0.19, -0.235, -0.40); rotation_degrees = Vector3(38, 20, 5)
	var black := Mats.plain(Color(0.035, 0.035, 0.037), 0.55); var grey := Mats.plain(Color(0.26, 0.26, 0.25), 0.42, 0.5); var chrome := Mats.plain(Color(0.6, 0.6, 0.58), 0.25, 0.9); var hide_ := Mats.plain(Color(0.13, 0.075, 0.045), 0.7)
	_box(Vector3(0.190, 0.045, 0.120), Vector3.ZERO, black); _box(Vector3(0.182, 0.006, 0.112), Vector3(0, 0.024, 0), grey); _box(Vector3(0.108, 0.006, 0.064), Vector3(-0.030, 0.028, -0.014), black)
	face = StandardMaterial3D.new(); face.albedo_color = Color(0.85, 0.72, 0.5); face.albedo_texture = _dial(); face.emission_enabled = true; face.emission = Color(1.0, 0.72, 0.38); face.emission_texture = face.albedo_texture; face.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY; face.roughness = 0.4; var q := MeshInstance3D.new(); var qm := PlaneMesh.new(); qm.size = Vector2(0.098, 0.054); q.mesh = qm; q.material_override = face; _add(q); q.position = Vector3(-0.030, 0.0322, -0.014)
	needle = Node3D.new(); body.add_child(needle); needle.position = Vector3(-0.030, 0.0336, 0.020); var n := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.0011, 0.0005, 0.047); n.mesh = b; n.material_override = Mats.plain(Color(0.02, 0.015, 0.012), 0.5); needle.add_child(n); n.position.z = -0.0245; n.layers = 2; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 2: var k := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.0105; c.bottom_radius = 0.012; c.height = 0.013; c.radial_segments = 18; k.mesh = c; k.material_override = [chrome, grey][i]; _add(k); k.position = Vector3(0.054, 0.033, -0.030 + i * 0.034); _box(Vector3(0.0016, 0.001, 0.009), Vector3(0.054, 0.0402, -0.033 + i * 0.034), black)
	for i in 4: _box(Vector3(0.015, 0.006, 0.010), Vector3(-0.066 + i * 0.020, 0.029, 0.038), [grey, grey, Mats.plain(Color(0.45, 0.05, 0.03), 0.4), grey][i])
	for x in [-0.097, 0.097]: _box(Vector3(0.012, 0.004, 0.34), Vector3(x, 0.012, 0.15), hide_, Vector3(-24, 0, 0))
	lamp = OmniLight3D.new(); lamp.light_color = Color(1.0, 0.79, 0.52); lamp.omni_attenuation = 0.72; lamp.shadow_enabled = true; lamp.shadow_blur = 1.4; lamp.light_size = 0.03; lamp.shadow_bias = 0.03; lamp.light_cull_mask = 0xFFFFD; lamp.light_energy = 0.0; add_child(lamp); near = OmniLight3D.new(); near.light_color = lamp.light_color; near.omni_range = 0.6; near.light_cull_mask = 2; add_child(near); near.position = Vector3(0.05, 0.16, 0.05); lamp.position = Vector3(0.02, 0.15, -0.08); lamp.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID if Game.touch else OmniLight3D.SHADOW_CUBE
func _add(m: MeshInstance3D) -> void: m.layers = 2; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; body.add_child(m)
func _box(s: Vector3, p: Vector3, m: Material, r := Vector3.ZERO) -> void: var n := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = s; n.mesh = b; n.material_override = m; _add(n); n.position = p; n.rotation_degrees = r
func _dial() -> Texture2D:   # a scale with no numbers on it
	var w := 196; var h := 108; var im := Image.create(w, h, true, Image.FORMAT_RGB8); im.fill(Color(0.93, 0.85, 0.66)); var c := Vector2(w * 0.5, h * 1.10); var r := h * 0.86
	for y in h: for x in w:
		var d := Vector2(x, y) - c; var a := atan2(d.x, -d.y); var l := d.length(); var k := im.get_pixel(x, y) * (1.0 - 0.25 * Vector2(x - w * 0.5, y - h * 0.5).length() / (w * 0.5))
		if a > -0.80 and a < 0.80:
			var t := (a + 0.80) / 1.60; if absf(l - r) < 1.0 + (1.6 if t > 0.78 else 0.0): k = Color(0.62, 0.07, 0.03) if t > 0.78 else Color(0.08, 0.06, 0.05)
			var f := t * 22.0; if absf(f - roundf(f)) < 0.13 and l < r and l > r - (13.0 if int(roundf(f)) % 4 == 0 else 7.0): k = Color(0.62, 0.07, 0.03) if t > 0.78 else Color(0.08, 0.06, 0.05)
		im.set_pixel(x, y, k)
	im.generate_mipmaps(); return ImageTexture.create_from_image(im)
func _process(dt: float) -> void:
	var m: float = Game.hud.meter.shown if Game.hud else 0.0; level = m; var t := clampf(m, 0.0, 1.0); glow = maxf(t, glow - dt * (0.16 + glow * 1.1)); needle.rotation.y = -lerpf(-0.80, 0.80, 0.19 + m * 0.81 if m > 0.0 else 0.19 + m * 0.6)
	var e: float = maxf((0.075 + 1.05 * glow) * pow(1.0 - clampf(Snd.hush * 1.06, 0.0, 1.0), 1.4), full) * (1.0 if on else 0.0) * Game.sets.bright
	lamp.position = Vector3(0.02, 0.15, -0.08); if back > 0.0: lamp.global_position = lamp.global_position.lerp(Game.player.cam.global_transform * Vector3(0.16, -0.16, 0.10), back)
	lamp.light_energy = 4.6 * e; lamp.omni_range = 6.0 + 13.0 * clampf(e, 0.0, 1.3); near.light_energy = 0.05 + 0.30 * e; lamp.visible = e > 0.002; face.emission_energy_multiplier = 0.10 * float(on) + 1.5 * e; body.visible = worn and not Game.busy
	position.y = lerpf(position.y, -0.235 - drop - 0.008 * absf(cos(Game.player.bob)) - 0.03 * float(Game.player.crouching), 1.0 - exp(-dt * 8.0)); rotation.z = 0.087 + 0.02 * sin(Game.player.bob)
