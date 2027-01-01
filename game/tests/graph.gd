extends Node
## Writes the floor plan the Hush walks, and every hiding place, for training its brain: graph.tscn
func _ready() -> void:
	Game.test = true; var m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var H = m.S.hush; var L := []; for h in m.W.hides: L.append([h[0], [h[1].x, h[1].y, h[1].z], [h[2].x, h[2].y, h[2].z]])
	var D := {}; for k in m.W.doors: var q: Vector3 = m.W.doors[k].middle(); D[k] = [q.x, q.y, q.z]
	var f := FileAccess.open("/tmp/graph.json", FileAccess.WRITE); f.store_string(JSON.stringify({"n": H.N, "e": H.E, "h": L, "d": D})); f.close(); print("GRAPH ", H.N.size(), " hides ", L.size()); get_tree().quit()
