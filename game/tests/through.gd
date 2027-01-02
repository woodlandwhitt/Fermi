extends Node
## Does anything that walks, walk through anything? Goes along every path the thing in the house can take with the doors open, then lets
## the people in the field, the deer and the one in the blanket chase a player round the yard, and looks for bodies inside walls and furniture.
var W; var P; var S; var seen := {}; var n := 0
func inside(p: Vector3, r: float, lo: float, hi: float) -> String:
	var q := PhysicsShapeQueryParameters3D.new(); var c := CylinderShape3D.new(); c.radius = r; c.height = hi - lo; q.shape = c; q.collision_mask = 1; q.transform = Transform3D(Basis(), p + Vector3(0, (lo + hi) * 0.5, 0)); q.exclude = [P.get_rid()]
	for h in W.get_world_3d().direct_space_state.intersect_shape(q, 4):
		var o: Node = h.collider; var nm := String(o.name); if o.get_parent(): nm = String(o.get_parent().name) + "/" + nm
		return nm
	return ""
func look(who: String, p: Vector3, r := 0.17, lo := 0.5, hi := 1.6) -> void:
	n += 1; var k := inside(p, r, lo, hi); if k != "": var id := who + " in " + k; if not seen.has(id): seen[id] = [0, p]
	if k != "": seen[who + " in " + k][0] += 1
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); var m = load("res://main.tscn").instantiate(); add_child(m)
	while m.S == null or m.load_l.visible: await get_tree().process_frame
	W = m.W; P = m.P; S = m.S; Game.flags["god"] = true; P.cam.current = true; for k in W.doors: W.doors[k].lock = ""; W.doors[k].toggle(false, true, true) if not W.doors[k].is_open else null
	for i in 150: await get_tree().physics_frame
	var e: PackedStringArray = Hush.E.split(" ")
	for j in range(0, e.size(), 2):
		var a: Array = Hush.N[e[j]]; var b: Array = Hush.N[e[j + 1]]; var A := Vector3(a[0], a[1], a[2]); var B := Vector3(b[0], b[1], b[2]); if absf(A.y - B.y) > 0.5: continue   # the stairs
		for i in 13: look("hush %s-%s" % [e[j], e[j + 1]], A.lerp(B, i / 12.0))
	Game.test = false
	for k in W.doors: if W.doors[k].is_open: W.doors[k].toggle(false, true, true)
	# the yard: everybody at once, and somebody running from them
	var run := [W.on(3, 12), W.on(-6, 23), W.on(4, 24), W.on(14, 12), W.on(11, -2), W.on(-4, 9), W.on(-12, 9.5), W.on(-14, -6), W.on(-9, -12), W.on(4, -14)]
	S.crowd.setup(); S.crowd.visible = true; for i in 13: S.crowd.place(i, run[i % 10].x + 1.5, run[i % 10].z + 1.0, 0.0)
	S.crowd.mode = "near"; S.crowd.min_d = 1.2; S.crowd.speed = 2.0; S.crowd.nerve = 0.1; P.light_on = false; W.set_tod("deep")
	for i in 4: S.herd.add(run[i * 2], true, true)
	S.coat.wait_at(W.on(8, 18.2), 0.0); S.coat.st = S.coat.RUN; S.coat.goal = Vector3.ZERO; S.hush.start(W.on(-17, 13), "yard")
	for i in run.size():
		for f in 260:
			P.put((run[i] as Vector3).lerp(run[(i + 1) % run.size()], f / 260.0) + Vector3(0, 0.1, 0), 0.0); await get_tree().physics_frame
			if S.coat.st == S.coat.KILL: S.coat.st = S.coat.RUN
			if f % 4: continue
			for q in S.crowd.people: if q.act: look("crowd", q.p)
			for q in S.herd.L: look("deer", q.p)
			look("blanket", S.coat.position); look("hush yard", S.hush.position)
	var bad := 0; for k in seen: print("THROUGH ", k, "  ", seen[k][0], " times, first at ", seen[k][1].snapped(Vector3.ONE * 0.01)); bad += 1
	print("THROUGH looked ", n, " times. ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()
