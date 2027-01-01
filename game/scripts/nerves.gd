class_name Nerves
extends RefCounted
## The other small neural network. It learns what gets to you.
## After every fright it watches what your hands did in the next two seconds: how fast you looked round, whether you ran, froze, backed off or
## reached for the light. Then it adjusts itself, and the next fright is the kind it thinks will work best on you, when you have stopped expecting one.
const CATS := ["behind", "above", "voice", "door", "light", "far", "near", "thing"]
const NI := 18
const NH := 10
static var w: Array = []          # input to hidden, hidden bias, hidden to out, out bias
static var used := {}
static var lessons := 0
var last := 0.35                  # how strongly you reacted to the last one
var idle := 30.0                  # since the last one
var base := 20.0                  # how fast you usually look about, in degrees a second
var watching := -1.0
var cat := ""
var x := PackedFloat32Array()
var peak := 0.0
var v0 := 0.0
var v1 := 0.0
var acts := 0.0
var py := Vector2.ZERO
var lit := false
static func born() -> void:   # its instincts, before it has met you
	if w.size() == 4: return
	var r := RandomNumberGenerator.new(); r.seed = 11; w = []
	for q in [NI * NH, NH, NH, 1]:
		var a := PackedFloat32Array(); a.resize(q); for i in q: a[i] = r.randfn(0.0, 0.35 if q > 10 else 0.1)
		w.append(a)
	var first := {"behind": 0.55, "above": 0.45, "voice": 0.60, "door": 0.42, "light": 0.35, "far": 0.50, "near": 0.85, "thing": 0.45}
	for i in 1600:
		var c: String = CATS[r.randi() % 8]; var v := PackedFloat32Array(); v.resize(NI); v[CATS.find(c)] = 1.0; for j in range(8, NI - 1): v[j] = r.randf()
		v[NI - 1] = 1.0; fit(v, clampf(first[c] * (1.0 - 0.55 * v[8]) * (0.65 + 0.35 * v[11]) * (0.7 + 0.3 * v[9]), 0.02, 0.98), 0.25)
static func read(d: Dictionary) -> void:
	born(); var a: Array = d.get("nerves", []); if a.size() == 4 and a[0].size() == NI * NH: for i in 4: w[i] = PackedFloat32Array(a[i])
	lessons = int(d.get("lessons", 0))
static func write(d: Dictionary) -> void: d.nerves = w.map(func(v): return Array(v)); d.lessons = lessons
static func run(v: PackedFloat32Array) -> Array:
	var h := PackedFloat32Array(); h.resize(NH); var o: float = w[3][0]
	for j in NH:
		var s: float = w[1][j]; for i in NI: s += w[0][j * NI + i] * v[i]
		h[j] = tanh(s); o += w[2][j] * h[j]
	return [1.0 / (1.0 + exp(-o)), h]
static func fit(v: PackedFloat32Array, y: float, rate: float) -> void:   # one step back through the whole net
	var q := run(v); var e: float = y - q[0]; var h: PackedFloat32Array = q[1]
	for j in NH:
		var g: float = e * w[2][j] * (1.0 - h[j] * h[j]); w[2][j] += rate * e * h[j]; w[1][j] += rate * g; for i in NI: w[0][j * NI + i] += rate * g * v[i]
	w[3][0] += rate * e
func features(c: String) -> PackedFloat32Array:
	var v := PackedFloat32Array(); v.resize(NI); v[CATS.find(c)] = 1.0; var P: Node = Game.player; var W: Node = Game.world
	v[8] = clampf(float(used.get(c, 0.0)) / 2.0, 0.0, 1.0); v[9] = tanh(idle / 40.0); v[10] = float(W.inside(P.global_position + Vector3(0, 0.6, 0))); v[11] = float(not P.light_on); v[12] = clampf(Vector2(P.velocity.x, P.velocity.z).length() / 4.0, 0.0, 1.0); v[13] = P.charge; v[14] = Game.chapter / 7.0; v[15] = last; v[16] = clampf(base / 90.0, 0.0, 1.0); v[17] = 1.0; return v
## How well each kind of fright would work on you right now. A little is added for the ones it knows least about.
func guess(c: String) -> float: return run(features(c))[0] + 0.22 / sqrt(1.0 + 3.0 * float(used.get(c, 0.0)))
func watch(c: String) -> void:
	if watching >= 0.0: _done()
	cat = c; x = features(c); watching = 0.0; peak = 0.0; acts = 0.0; var P: Node = Game.player; v0 = Vector2(P.velocity.x, P.velocity.z).length(); v1 = v0; lit = P.light_on
func _done() -> void:
	watching = -1.0; var r := clampf(0.60 * smoothstep(0.0, 260.0, peak - base * 1.3) + 0.30 * clampf(absf(v1 - v0) / 2.2, 0.0, 1.0) + 0.25 * acts, 0.0, 1.0); fit(x, r, 0.12); last = r; idle = 0.0; lessons += 1
	for k in used: used[k] = float(used[k]) * 0.85
	used[cat] = float(used.get(cat, 0.0)) + 1.0; Mind.remember()
func step(dt: float) -> void:
	var P: Node = Game.player; if P == null: return
	idle += dt; var a := Vector2(P.yaw, P.pitch); var rate := (a - py).length() / maxf(dt, 0.001) if py != Vector2.ZERO else 0.0; py = a; if rate > 2000.0: rate = 0.0
	if watching < 0.0: base = lerpf(base, rate, 1.0 - exp(-dt * 0.25)); return
	watching += dt; peak = maxf(peak, rate); var v := Vector2(P.velocity.x, P.velocity.z).length(); if absf(v - v0) > absf(v1 - v0): v1 = v
	if P.light_on != lit: lit = P.light_on; acts = minf(1.0, acts + 0.6)
	if P.holding or P.crouching and watching < 1.5: acts = maxf(acts, 0.4)
	if watching > 2.3: _done()
