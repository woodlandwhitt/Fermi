extends Node
var free_roam := false
var roam_entities := true
var S: Node = null
## The screens, on their own, at a phone's shape.  ui.tscn  ->  /tmp/shots/ui_*.png
func snap(n: String) -> void:
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/shots/ui_%s.png" % n); print("UI ", n)
func _ready() -> void:
	Snd.mute = true; Game.touch = true; Game.lines = JSON.parse_string(FileAccess.get_file_as_string("res://assets/lines.json")); var bg := ColorRect.new(); bg.color = Color(0.10, 0.11, 0.12); bg.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(bg)
	var h = load("res://scripts/hud.gd").new(); add_child(h); h.black.color.a = 0.0; h.show_game(true); await get_tree().process_frame
	Game.batteries = 3; for k in ["flashlight", "housekey", "fuse", "clock", "crank", "tape1", "tape2", "tape5", "tape6", "hat"]: Game.inv.append(k)
	await snap("play"); h.bag(); await snap("bag"); h.close_all(); h.pause(); await snap("pause")
	for b in h.find_children("*", "Button", true, false): if b.text == "Settings": b.pressed.emit(); break
	await snap("settings"); h.close_all(); free_roam = true; h.pause(); await snap("pause2"); h.close_all(); Game.subtitle.emit("Dad", Game.lines.p05[1], 9.0); h.title("FERMI", "Where is everybody?", 3.0, 150); await get_tree().create_timer(2.4).timeout; await snap("title"); h.read("The grey one", "The grey one isn't ours. She comes to this door at six, every night, and puts her feet on the glass.\n\nLet her in. She only wants the fire.\n\nCount the cats first.\n\nIf there is a grey one in here already, leave the door shut."); await snap("note"); get_tree().quit()
