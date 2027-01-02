class_name Door
extends Node3D
## A hinged door that people and other things can open.
var leaf: AnimatableBody3D
var is_open := false
var lock := ""          # item id that opens it, or "x" for never
var why := "Locked."
var line := ""
var swing := 90.0
var base := 0.0
var size := Vector2(0.92, 2.05)
var heavy := false
var tw: Tween
var hook: Callable      # anything the door does before it is a door; true if that was all
signal opened
signal tried
func setup(mesh: Mesh, scl: Vector3, yaw: float, sw: float) -> void:
	base = yaw; swing = sw; rotation_degrees.y = yaw; leaf = AnimatableBody3D.new(); leaf.sync_to_physics = false; add_child(leaf)
	var m := MeshInstance3D.new(); m.mesh = mesh; m.scale = scl; leaf.add_child(m)
	for i in mesh.get_surface_count(): m.set_surface_override_material(i, Mats.surface(mesh.surface_get_material(i).resource_name))
	Mats.shadow(m); var b := mesh.get_aabb(); size = Vector2(b.size.x * scl.x, b.size.y * scl.y); var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(size.x, size.y, 0.05); c.shape = s; c.position = Vector3(size.x / 2, size.y / 2, 0); leaf.add_child(c)
	leaf.collision_layer = 1 | 2; leaf.set_meta("prompt", func(): return ("Close" if is_open else ("Unlock" if lock != "" and Game.has(lock) else "Open"))); leaf.set_meta("act", use)
## Does it swing out over where this is standing?
func in_way(p: Vector3) -> bool:
	for k in [0.35, 0.7, 1.0]: var q := to_global(Basis(Vector3.UP, deg_to_rad(swing * k)) * Vector3(size.x * 0.8, 0, 0)); if Vector2(q.x - p.x, q.z - p.z).length() < 0.62: return true
	return false
func middle() -> Vector3: return to_global(Vector3(size.x / 2, 1.0, 0))
func use() -> void:
	if hook.is_valid() and hook.call(): return
	if lock != "":
		if Game.has(lock):
			lock = ""; Snd.at("unlock", middle()); Game.make_noise(middle(), 5.0, "door"); tried.emit(); return
		Snd.at("locked", middle(), -2.0); Game.make_noise(middle(), 6.0, "door"); Game.toast.emit(why); tried.emit()
		if line != "": var l := line; line = ""; Snd.say(l)
		return
	toggle(Game.player and Game.player.crouching)
func toggle(slow := false, quiet := false, by_it := false, fast := false) -> void:
	is_open = not is_open; var t := 1.5 if slow and by_it else (1.9 if slow else (0.26 if fast else (1.3 if heavy else 0.85)))
	if tw: tw.kill()
	tw = create_tween(); tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); tw.tween_property(leaf, "rotation_degrees:y", swing if is_open else 0.0, t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT if slow else Tween.EASE_OUT)
	if not quiet:
		Snd.at("barn_creak" if heavy else ["door_open", "door_open2"].pick_random() if is_open else "door_close", middle(), -12.0 if slow else -4.0, 20.0, randf_range(0.8, 1.0))
		if not by_it: Game.make_noise(middle(), 3.0 if slow else 8.0, "door")
	if is_open: opened.emit()
func slam() -> void:
	is_open = false; if tw: tw.kill()
	tw = create_tween(); tw.tween_property(leaf, "rotation_degrees:y", 0.0, 0.12); Snd.at("door_slam", middle(), 5.0, 40.0)
