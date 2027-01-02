extends Node3D
## An Upright. A deer that has had standing described to it.
var an: AnimationPlayer
var home := Vector3.ZERO
var on := false
var looked := 0.0
var leave := false
func _ready() -> void:
	var m: Node3D = load("res://assets/creatures/upright.glb").instantiate(); add_child(m); an = m.find_children("*", "AnimationPlayer", true, false)[0]
	for o in m.find_children("*", "MeshInstance3D", true, false): o.extra_cull_margin = 2.0; for i in o.mesh.get_surface_count(): o.set_surface_override_material(i, Mats.creature("skull_d.jpg", "skull_n.jpg", Color(0.95, 0.92, 0.86), 0.55, 0.2, 0.0, 8.0) if o.name.begins_with("Skull") else Mats.creature("upright_d.jpg", "upright_n.jpg", Color(0.9, 0.88, 0.85), 0.6, 0.45, 0.0, 9.0))
	for a in ["stand", "walk"]: an.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	visible = false
func show_at(p: Vector3) -> void: home = p; position = p; visible = true; on = true; looked = 0.0; leave = false; an.play("stand"); reset_physics_interpolation()
func stop() -> void: on = false; visible = false
func _physics_process(dt: float) -> void:
	if not on: return
	var c := get_viewport().get_camera_3d(); var p := c.global_position; var v := p - position; v.y = 0; rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), dt * 1.5); var see := c.is_position_in_frustum(position + Vector3(0, 1.8, 0)) and v.length() < 48.0
	if see:
		looked += dt
		if looked > 1.4 and an.current_animation == "stand" and not leave:
			an.play("tilt", 0.3); an.speed_scale = 0.8; leave = true; Snd.at("bone_3", position + Vector3.UP * 2, -2.0, 40.0, 0.6)
	elif leave:
		stop(); Game.set_flag("upright_seen")
	# it keeps the distance you keep: walk at it and it walks back into the trees
	var pv: Vector3 = Game.player.velocity if Game.player else Vector3.ZERO; var toward := pv.dot(-v.normalized()) if v.length() > 0.1 else 0.0
	if v.length() < 15.0 and toward > 0.5: position = Game.world.squeeze(position, position - v.normalized() * toward * dt, 0.3); position.y = Game.world.ground(position.x, position.z); an.play("walk", 0.3)
	elif an.current_animation == "walk": an.play("stand", 0.4)
