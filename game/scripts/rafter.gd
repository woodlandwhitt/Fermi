extends Node3D
## The Rafter. It was asleep before they put the electric in. Light wakes it.
var an: AnimationPlayer
var body: Node3D
var wake := 0.0
var st := "off"
var spot := 0
var warned := false
const SPOTS := [Vector3(2.6, 6.61, 0.6), Vector3(6.7, 6.61, -1.2), Vector3(-3.0, 6.61, -1.6), Vector3(-3.0, 6.61, -4.9)]
signal caught
func _ready() -> void:
	body = load("res://assets/creatures/rafter.glb").instantiate(); add_child(body); an = body.find_children("*", "AnimationPlayer", true, false)[0]; var mt := Mats.creature("rafter_d.jpg", "rafter_n.jpg", Color(0.95, 0.92, 0.9), 0.55, 0.3, 0.0, 9.0)
	for o in body.find_children("*", "MeshInstance3D", true, false):
		o.extra_cull_margin = 2.0
		for i in o.mesh.get_surface_count(): o.set_surface_override_material(i, Mats.plain(Color(0.02, 0.016, 0.013), 0.5) if o.name.begins_with("Hair") else mt)
	for a in ["fold", "crawl"]: an.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	visible = false
func start() -> void: st = "sleep"; visible = true; wake = 0.0; warned = false; hang(0)
func hang(i: int) -> void: spot = i; an.play("fold", 0.0); body.position = Vector3(0, 0, 0); body.rotation = Vector3(0, 0, PI); position = Game.world.barn(SPOTS[i]); rotation.y = deg_to_rad(Game.world.lay.barn.yaw) + i * 1.3; body.position.y = 0.62; reset_physics_interpolation()
func stop() -> void: st = "off"; visible = false
func _physics_process(dt: float) -> void:
	if st != "sleep": return
	var p: Node = Game.player; if Game.world.space_at(p.global_position + Vector3(0, 0.5, 0)) != "barn": wake = move_toward(wake, 0.0, dt); return
	var d := global_position.distance_to(p.global_position); Snd.fear = maxf(Snd.fear * 0.98, smoothstep(9.0, 3.0, d) * 0.6 + wake * 0.4)
	if p.light_on:
		var aim: float = (-p.lamp.global_basis.z).dot((global_position - p.lamp.global_position).normalized()); wake += dt * (1.6 if aim > 0.88 else 0.55)
		if wake > 0.25 and not warned: warned = true; Snd.at("bone_%d" % (randi() % 6), global_position, 5.0, 30.0, 0.6); Snd.at("hiss", global_position, -4.0, 30.0, 0.7)
	else: wake = move_toward(wake, 0.0, dt * 0.35); if wake < 0.05: warned = false
	if wake > 1.0: st = "kill"; caught.emit()
func drop_on(cam: Camera3D) -> void:
	var f := -cam.global_basis.z; f.y = 0; f = f.normalized(); body.rotation = Vector3.ZERO; body.position = Vector3.ZERO; position = Game.player.global_position + f * 1.15 + Vector3(0, -0.1, 0); rotation.y = atan2(-f.x, -f.z); reset_physics_interpolation(); an.play("grab", 0.0); an.speed_scale = 1.3
