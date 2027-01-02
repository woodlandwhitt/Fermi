extends Node
## The title screen after three endings, the chapter list, the bag, and the credits.
var m
func snap(n: String) -> void:
	RenderingServer.render_loop_enabled = true; for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/shots/menu_%s.png" % n); print("MENU ", n); RenderingServer.render_loop_enabled = false
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots"); AudioServer.set_bus_mute(0, true); Game.sets.quality = 0; Game.ends = ["answer", "listen", "stand"]; Game.ends.erase("listen"); Game.ends.append("silence"); Game.set_meta("fast", true); RenderingServer.render_loop_enabled = false; m = load("res://main.tscn").instantiate(); m.again = "menu"; add_child(m)
	while m.S == null or m.load_l.visible or m.menu == null: await get_tree().process_frame
	await get_tree().create_timer(3.5).timeout; await snap("title"); for b in m.menu.find_children("*", "Button", true, false): if b.text == "Chapters": b.pressed.emit(); break
	await get_tree().create_timer(0.5).timeout; await snap("chapters"); Game.ends = []; await m._leave_menu(); m.P.cam.current = true; Game.chapter = 7; for k in ["housekey", "fuse", "crystal", "tape7"]: Game.inv.append(k)
	m.hud.black.color.a = 0.0; Game.cine = false; m.hud.show_game(true); m.S.goal("Put the crystal back.  Break the dishes.  Or go and stand with them"); await get_tree().create_timer(1.5).timeout; m.hud.bag(); await get_tree().process_frame; for b in m.hud.bagp.find_children("*", "Button", true, false): if b.text == "Main fuse": b.button_pressed = true
	await get_tree().create_timer(0.4).timeout; await snap("bag"); m.hud.close_all(); await get_tree().create_timer(0.4).timeout; await snap("goal"); var a := Answer.new(); m.S.add_child(a); a.S = m.S; a.W = m.W; a.P = m.P; m.hud.show_game(false); m.hud.black.color = Color(0, 0, 0, 1); a._credits("stand"); await get_tree().create_timer(9.0).timeout; await snap("credits1"); await get_tree().create_timer(9.0).timeout; await snap("credits2"); await get_tree().create_timer(9.0).timeout; await snap("credits3"); get_tree().quit()
