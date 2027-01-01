extends Node
## Does the brain in the game think the same thoughts as the one that was trained? Compares against /tmp/mind_test.json, then times it.
func _ready() -> void:
	var T: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/mind_test.json")); var G: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/graph.json")); var M := Mind.new(); var hs := []; for h in G.h: hs.append([h[0], Vector3(h[1][0], h[1][1], h[1][2]), Vector3(h[2][0], h[2][1], h[2][2])])
	var t0 := Time.get_ticks_usec(); M.setup(G.n, String(G.e).split(" "), hs); print("setup ms ", (Time.get_ticks_usec() - t0) / 1000.0, " places ", M.n, " of ", M.n0); var bad := 0; var f := func(a: Array) -> PackedFloat32Array: return PackedFloat32Array(a)
	for c in T.cases:
		M.habit = f.call(c.habit); var o: Dictionary = M._work({"b": f.call(c.b), "ev": f.call(c.ev), "mem": f.call(c.mem), "seen": f.call(c.seen), "habit": f.call(c.habit), "since": c.since, "cover": c.cover, "now": c.now, "here": int(c.here), "tgt": int(c.tgt), "there": c.there, "will": true, "heat": 1.0, "r": [0.5, 0.5]})
		var e := 0.0; for i in M.n: e = maxf(e, absf(o.b[i] - c.b2[i]))
		var e2 := 0.0; for i in M.n: e2 = maxf(e2, absf(o.v[i] - c.v[i]))
		var e3 := 0.0; for i in 3: e3 = maxf(e3, absf(o.pl[i] - c.pl[i]))
		print("belief off by ", snapped(e, 0.00001), "  will off by ", snapped(e2, 0.0001), "  pace off by ", snapped(e3, 0.0001)); if e > 0.002 or e2 > 0.02 or e3 > 0.02: bad += 1
	t0 = Time.get_ticks_usec(); for i in 40: M._work({"b": M.b.duplicate(), "ev": M.ev, "mem": M.mem, "seen": M.seen, "habit": M.habit, "since": 3.0, "cover": 0.3, "now": 0.0, "here": 3, "tgt": 5, "there": false, "will": i % 2 == 0, "heat": 0.5, "r": [0.5, 0.5]})
	print("one thought ms ", (Time.get_ticks_usec() - t0) / 40000.0); print("MIND OK" if bad == 0 else "MIND DIFFERS"); get_tree().quit()
