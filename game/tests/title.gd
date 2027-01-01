extends Node
## The title screen, as it really looks.
func _ready() -> void:
	AudioServer.set_bus_mute(0, true); Game.sets.quality = 1; Game.set_meta("fast", true); RenderingServer.render_loop_enabled = false; var m = load("res://main.tscn").instantiate(); m.again = "menu"; add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	while m.menu == null: await get_tree().process_frame
	await get_tree().create_timer(3.5).timeout
	for k in 2:
		RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await RenderingServer.frame_post_draw; OS.delay_msec(20000); await get_tree().process_frame; await RenderingServer.frame_post_draw; RenderingServer.render_loop_enabled = false; get_viewport().get_texture().get_image().save_png("/tmp/shots/title_%d.png" % k); await get_tree().create_timer(9.0).timeout
	get_tree().quit()
