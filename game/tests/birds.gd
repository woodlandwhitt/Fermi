extends Node
## The birds: do they come down to feed, go up when you run at them, come back to roost at night, and stay out of the buildings?
var m
func f(n: int) -> void: for i in n: await get_tree().process_frame
func st() -> String:
	var c := [0, 0, 0, 0]; for v in m.W.homestead.buzz.birds: c[v.st] += 1
	return "perched %d flying %d circling %d feeding %d" % c
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	var W = m.W; var P = m.P; var B = W.homestead.buzz; var heard := [0]; Game.noise.connect(func(_p, r, w): if w == "wings": heard[0] += 1)
	Game.cine = false; Game.chapter = 1; W.set_tod("day"); P.cam.current = true; P.put(W.on(-14, 20), 0.0); var bad := 0; var inb := 0
	for i in 90:
		await f(60); for v in B.birds: if v.st in [1, 2] and W.inside(v.p): inb += 1
		if i % 30 == 29: print("BIRDS ", st())
	var fed := 0; for v in B.birds: fed += int(v.st == 3)
	if fed == 0: bad += 1; print("FAIL nobody came down to eat")
	P.put(B.meal + Vector3(6, 0.1, 0), 90.0); P.velocity = Vector3(-4.5, 0, 0); await f(2); Game.make_noise(P.global_position + Vector3(0.1, 0, 0), 30.0, "step"); await f(200); print("BIRDS run at: ", st(), " heard ", heard[0])
	if heard[0] == 0: bad += 1; print("FAIL they didn't go up")
	P.put(W.on(-14, 20), 0.0); P.velocity = Vector3.ZERO; W.set_tod("night"); Game.chapter = 2; await f(60 * 70); print("BIRDS night: ", st()); for v in B.birds: if v.st in [1, 2]: bad += 1; print("FAIL still up at night ", v.p, " ", v.to, " ", v.air)
	B.go("barn"); await f(60 * 45); print("BIRDS barn: ", B.at, " ", st(), " in buildings ", inb); if B.at != "barn": bad += 1; print("FAIL didn't move")
	for v in B.birds: if v.st == 0 and v.n.visible and v.n.position.distance_to(B._spot(v)) > 0.3: bad += 1; print("FAIL off its perch")
	print("BIRDS ", "OK" if bad == 0 and inb < 12 else "BAD"); get_tree().quit()
