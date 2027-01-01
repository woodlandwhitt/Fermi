class_name Mind
extends RefCounted
## What the thing in the house thinks. Two very small neural networks, trained on thousands of pretend hunts (tools/mind/train.py).
## One keeps a picture of where you might be: a number for every room, door and hiding place. The other looks at that picture and decides
## where to go and whether to stand and listen, walk or run. Neither is ever told where you are. All it gets is what it could have heard.
## It goes on learning while you play: which hiding places you like, and, each time a hunt is over and it knows where you had been, how it
## should have known.
const DT := 0.5
var n := 0
var n0 := 0                       # places to stand; hiding places come after them
var names: PackedStringArray = []
var X: PackedVector3Array = []
var nb: Array[PackedInt32Array] = []
var D: PackedFloat32Array = []    # how far it is to walk from anywhere to anywhere
var out: PackedInt32Array = []    # for a hiding place, where you would stand to open it
var lvl: PackedInt32Array = []
var b: PackedFloat32Array = []    # how likely you are to be at each place
var ev: PackedFloat32Array = []   # what it heard just now, and where
var mem: PackedFloat32Array = []  # what it has heard lately
var seen: PackedFloat32Array = [] # where it has just stood, and found nobody
var habit: PackedFloat32Array = []
var since := 20.0
var now := 0.0
var tgt := 0
var pace := 1
var here := 0
var still := 0.0
var heat := 0.5                   # how often it changes its mind
var sure := 0.0                   # how likely the likeliest place is
var thoughts := 0
var task := -1
var turn := 0
var res := {}
static var net := {}
static var liked := {}            # how often you have used each hiding place, across every game
static var tuned := {}            # what it has learned since it was trained
var ok: PackedByteArray = []       # where it is allowed to go
var diary: Array = []             # the last half minute of thinking, kept until it finds out where you were
func setup(pts: Dictionary, edges: PackedStringArray, hides: Array) -> void:
	wake()
	for k in pts: names.append(k); X.append(Vector3(pts[k][0], pts[k][1], pts[k][2]))
	n0 = names.size(); var E: Array[Vector2i] = []; for j in range(0, edges.size(), 2): E.append(Vector2i(names.find(edges[j]), names.find(edges[j + 1])))
	out.resize(n0); for i in n0: out[i] = i
	for h in hides:
		var bi := 0; var bd := 1e9; for i in n0: var d := X[i].distance_to(h[2]) + (6.0 if absf(X[i].y - h[2].y) > 1.0 else 0.0); if d < bd: bd = d; bi = i
		if bd > 9.0: continue
		E.append(Vector2i(names.size(), bi)); names.append("hide:" + h[0]); X.append(Vector3(h[1].x, h[2].y, h[1].z)); out.append(bi)
	n = names.size(); nb.resize(n); for i in n: nb[i] = PackedInt32Array()
	D.resize(n * n); D.fill(1e6); for i in n: D[i * n + i] = 0.0; lvl.append(roundi((X[i].y + 2.1) / 2.7))
	for e in E: nb[e.x].append(e.y); nb[e.y].append(e.x); var l := maxf(0.3, X[e.x].distance_to(X[e.y])); D[e.x * n + e.y] = l; D[e.y * n + e.x] = l
	for k in n: for i in n:
		var a := D[i * n + k]; if a > 9e5: continue
		var r := i * n; var q := k * n; for j in n: var w := a + D[q + j]; if w < D[r + j]: D[r + j] = w
	for a: String in ["b", "ev", "mem", "seen", "habit"]: var z := PackedFloat32Array(); z.resize(n); set(a, z)
	forget()
static func _read() -> Dictionary:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/mind.json")); var o := {}
	for k in ["b", "w"]: o[k] = {"i": int(j[k].i), "h": int(j[k].h), "w": j[k].w.map(func(v): return PackedFloat32Array(v))}
	o.p = j.p.map(func(v): return PackedFloat32Array(v)); o.lean = PackedFloat32Array(j.lean); o.c0 = o.b.w[4].duplicate()
	var u = JSON.parse_string(FileAccess.get_file_as_string("user://mind.json")) if FileAccess.file_exists("user://mind.json") and not Game.test else {}; if not u is Dictionary: u = {}
	liked = u.get("liked", {}); Hush.trust = u.get("trust", {}); var t: Array = u.get("c", []); if t.size() == o.b.w[4].size(): o.b.w[4] = PackedFloat32Array(t)
	Nerves.read(u); return o
## What both nets have learned about you, kept between games.
static func remember() -> void:
	if Game.test or net.is_empty(): return
	var d := {"liked": liked, "trust": Hush.trust, "c": Array(net.b.w[4])}; Nerves.write(d); var f := FileAccess.open("user://mind.json", FileAccess.WRITE); if f: f.store_string(JSON.stringify(d))
static func wake() -> void: if net.is_empty(): net = _read()
static func wipe() -> void:   # from Settings: it forgets you
	liked = {}; Hush.trust = {}; if not net.is_empty(): net.b.w[4] = net.c0.duplicate()
	Nerves.w = []; Nerves.used = {}; Nerves.lessons = 0; Nerves.born(); remember()
func forget() -> void:   # a new hunt. It has no idea
	for i in n: b[i] = 1.0 / n; ev[i] = 0.0; mem[i] = 0.0; seen[i] = 0.0; habit[i] = 0.0
	for i in range(n0, n): habit[i] = clampf(float(liked.get(names[i].substr(5), 0.0)) / 3.0, 0.0, 1.0)
	since = 20.0; now = 0.0; diary.clear(); still = 0.0; pace = 1; tgt = here; turn = 0
func nearest(p: Vector3, to := -1) -> int:
	var bi := 0; var bd := 1e9; for i in (n0 if to < 0 else to): var d := X[i].distance_squared_to(p) + (30.0 if absf(X[i].y - p.y) > 1.5 else 0.0); if d < bd: bd = d; bi = i
	return bi
func id(hide: String) -> int: return names.find("hide:" + hide)
## It heard something, about there, about that loud (0 to 1).
func hear(p: Vector3, loud: float) -> void:
	since = 0.0; now = 1.0; for i in n: var e := exp(-X[i].distance_squared_to(p) / 3.38) * (0.35 + 0.65 * loud); if e > ev[i]: ev[i] = e
func stood(at: int, radius := 2.1) -> void:   # nobody here
	for i in n0: if lvl[i] == lvl[at] and X[i].distance_to(X[at]) < radius: seen[i] = 1.0
func there() -> bool: return here == out[tgt] and (tgt < n0 or still >= 1.5)
## Half a second of thought, on a thread of its own. Call it every frame with what has changed.
func think(cover: float) -> void:
	if task >= 0: return
	for i in n: mem[i] = maxf(mem[i] * 0.93, ev[i]); seen[i] *= 0.965
	var inp := {"b": b.duplicate(), "ev": ev.duplicate(), "mem": mem.duplicate(), "seen": seen.duplicate(), "habit": habit, "since": since, "cover": cover, "now": now, "here": here, "tgt": tgt, "there": there(), "will": turn % 2 == 0, "heat": heat, "ok": ok, "r": [randf(), randf()]}
	turn += 1; for i in n: ev[i] = 0.0
	now = 0.0; since += DT; task = WorkerThreadPool.add_task(func(): res = _work(inp))
## Takes the finished thought. True when it has made up its mind about something.
func ready_() -> bool:
	if task < 0 or not WorkerThreadPool.is_task_completed(task): return false
	WorkerThreadPool.wait_for_task_completion(task); task = -1; thoughts += 1; b = res.b; sure = res.sure; diary.append([res.h, res.b]); if diary.size() > 60: diary.pop_front()
	if not res.has("tgt"): return false
	tgt = res.tgt; pace = res.pace; return true
func stop() -> void: if task >= 0: WorkerThreadPool.wait_for_task_completion(task); task = -1
static func layer(x: PackedFloat32Array, ni: int, w: PackedFloat32Array, c: PackedFloat32Array, no: int, n_: int) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(n_ * no)
	for k in n_:
		var a := k * ni; var z := k * no; var q := 0
		for j in no:
			var s := c[j]; for i in ni: s += w[q] * x[a + i]; q += 1
			o[z + j] = tanh(s)
	return o
func body(x: PackedFloat32Array, m: Dictionary) -> PackedFloat32Array:   # each place on its own, then again with its neighbours
	var ni: int = m.i; var nh: int = m.h; var h := layer(x, ni, m.w[0], m.w[1], nh, n); var y := PackedFloat32Array(); y.resize(n * nh * 2)
	for k in n:
		var z := k * nh * 2; var a := k * nh; for j in nh: y[z + j] = h[a + j]
		var L := nb[k]; var f := 1.0 / L.size(); for e in L: var q := e * nh; for j in nh: y[z + nh + j] += h[q + j] * f
	return layer(y, nh * 2, m.w[2], m.w[3], nh, n)
static func softmax(v: PackedFloat32Array, t := 1.0) -> PackedFloat32Array:
	var mx := -1e9; for x in v: mx = maxf(mx, x)
	var s := 0.0; var o := PackedFloat32Array(); o.resize(v.size()); for i in v.size(): o[i] = exp((v[i] - mx) / t); s += o[i]
	for i in v.size(): o[i] /= s
	return o
static func pick(p: PackedFloat32Array, r: float) -> int:
	for i in p.size(): r -= p[i]; if r <= 0.0: return i
	return p.size() - 1
func _work(q: Dictionary) -> Dictionary:
	var B: PackedFloat32Array = q.b; var m: Dictionary = net.b; var ld := PackedFloat32Array(); ld.resize(n); var hr: int = q.here * n; var ts: float = tanh(q.since / 10.0)
	for i in n: ld[i] = 0.7 * B[i]
	for j in n: var L := nb[j]; var s := 0.3 * B[j] / L.size(); for i in L: ld[i] += s
	var x := PackedFloat32Array(); x.resize(n * 11)
	for i in n: ld[i] = log(ld[i] + 1e-4); var a := i * 11; x[a] = ld[i] / 9.0 + 1.0; x[a + 1] = log(B[i] + 1e-4) / 9.0 + 1.0; x[a + 2] = q.ev[i]; x[a + 3] = q.mem[i]; x[a + 4] = q.seen[i]; x[a + 5] = float(i >= n0); x[a + 6] = q.habit[i]; x[a + 7] = tanh(D[hr + i] / 10.0); x[a + 8] = ts; x[a + 9] = q.cover; x[a + 10] = q.now
	var h := body(x, m); var nh: int = m.h; var z := PackedFloat32Array(); z.resize(n)
	for i in n:
		var s: float = ld[i] + m.w[5][0]; for j in nh: s += m.w[4][j] * h[i * nh + j]
		z[i] = s
	B = softmax(z); var o := {"b": B, "h": h, "sure": 0.0}; for v in B: o.sure = maxf(o.sure, v)
	if not q.will: return o
	m = net.w; nh = m.h; x = PackedFloat32Array(); x.resize(n * 12); var t := PackedFloat32Array(); t.resize(n)
	for i in n: var a := i * 12; x[a] = sqrt(B[i]); x[a + 1] = log(B[i] + 1e-4) / 9.0 + 1.0; x[a + 2] = tanh(D[hr + i] / 10.0); x[a + 3] = q.seen[i]; x[a + 4] = float(i >= n0); x[a + 5] = q.habit[i]; x[a + 6] = q.mem[i]; x[a + 7] = ts; x[a + 8] = float(i == q.tgt and not q.there); x[a + 9] = float(i == q.here); x[a + 10] = q.cover; x[a + 11] = float(lvl[i] == lvl[q.here])
	h = body(x, m)
	for i in n:
		var s: float = m.w[5][0]; for j in nh: s += m.w[4][j] * h[i * nh + j]
		for j in 12: s += net.lean[j] * x[i * 12 + j]
		t[i] = s
	var p := softmax(t); var tt := t; if q.get("ok", PackedByteArray()).size() == n: tt = t.duplicate(); for i in n: if q.ok[i] == 0: tt[i] -= 60.0
	var g := PackedFloat32Array(); g.resize(nh * 2); for i in n: for j in nh: g[j] += h[i * nh + j] / n; g[nh + j] += p[i] * h[i * nh + j]
	var pl := PackedFloat32Array()
	for k in 3:
		var s: float = net.p[1][k]; for j in nh * 2: s += net.p[0][k * nh * 2 + j] * g[j]
		pl.append(s)
	o.v = t; o.pl = pl; o.tgt = pick(softmax(tt, q.heat), q.r[0]); o.pace = pick(softmax(pl, q.heat), q.r[1]); return o
# ---------------------------------------------------------------- learning on the job
## You used a hiding place. It will think of that one sooner next time.
static func used(hide: String, w := 1.0) -> void:
	for k in liked: liked[k] = float(liked[k]) * 0.94
	liked[hide] = float(liked.get(hide, 0.0)) + w
## The hunt is over and it knows where you were. It goes back over the last of it and shifts its weights towards having known.
func lesson(at: int, rate := 0.02) -> void:
	if at < 0 or diary.is_empty(): return
	var w: PackedFloat32Array = net.b.w[4]; var nh := w.size(); var g := PackedFloat32Array(); g.resize(nh); var k := mini(diary.size(), 16)
	for d in diary.slice(-k): for i in n: var e: float = (1.0 if i == at else 0.0) - d[1][i]; if absf(e) > 0.004: for j in nh: g[j] += e * d[0][i * nh + j] / k
	for j in nh: w[j] = clampf(w[j] + rate * g[j] - 0.02 * (w[j] - net.c0[j]), net.c0[j] - 0.6, net.c0[j] + 0.6)
	net.b.w[4] = w; diary.clear(); remember()
