extends Node
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); var m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; for q in [Vector2(128, 112), Vector2(104, 92), Vector2(60, 63.2), Vector2(36.5, 47.4)]: print("CAR ", q, " -> ", W.at(q.x, q.y, 0.0)); 
	print("START ", W.start_at()); get_tree().quit()
