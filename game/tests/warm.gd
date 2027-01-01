extends Node
## Starts the way a phone does, warm-up and photographs and all, and checks that everything is put back where it was.
func _ready() -> void:
	AudioServer.set_bus_mute(0, true); Game.sets.quality = 0; var t0 := Time.get_ticks_msec(); var m = load("res://main.tscn").instantiate(); m.again = "menu"; add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	while m.menu == null: await get_tree().process_frame
	var W = m.W; var S = m.S; var bad := []; for k in W.lamps: if W.lamps[k].on: bad.append("lamp " + k)
	if S.hush.visible: bad.append("hush"); 
	if S.rafter.visible: bad.append("rafter")
	if S.upright.visible: bad.append("upright")
	if S.coat.visible: bad.append("coat")
	for p in S.crowd.people: if p.n.visible and S.crowd.visible: bad.append("crowd"); break
	if not S.herd.L.is_empty(): bad.append("deer left behind")
	if m.P.light_on or m.P.lamp.visible: bad.append("flashlight")
	if W.power: bad.append("power")
	if get_viewport().scaling_3d_scale < 0.5: bad.append("scale %.2f" % get_viewport().scaling_3d_scale)
	print("WARM started in %.0f s, photos %d, left wrong: %s, black %.2f, fov %.0f, chapter %s" % [(Time.get_ticks_msec() - t0) / 1000.0, W.ptex.size(), bad, m.hud.black.color.a, m.cam.fov, Game.chapter]); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/shots/warm.png"); get_tree().quit()
