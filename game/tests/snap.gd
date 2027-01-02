extends Node
## The last photograph, taken the way the game takes it.
func _ready() -> void:
	AudioServer.set_bus_mute(0, true); Game.test = true; Game.sets.quality = 1; Game.set_meta("nowarm", true); var m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var s = load("res://tests/scenes.gd"); var a = s.a7(m); a._hub(); a.her.visible = false; a.H.visible = false; for i in 13: if i != 11: a.K.people[i].n.visible = false
	m.W.homestead.buzz.visible = false; var at: Vector3 = m.W.on(a.GAP.x, a.GAP.y); a.F.person("nell", "stand", at, 0.0); var r: Array = await m.snap(at); var im: Image = r[0].get_image(); im.save_png("/tmp/shots/snap.png"); print("SNAP ", r[1], " ", im.get_size()); get_tree().quit()
