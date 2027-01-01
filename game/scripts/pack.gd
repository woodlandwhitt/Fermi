class_name Pack
extends RefCounted
## One tiny neural network, shared by everybody in the field and by the deer. Each of them runs it for itself, about four times a second.
## It is told what anyone standing there could see: where you are, which way you are facing, how fast you are going, who is next to it, and
## which directions you have a habit of not checking. It answers with one step. Trained in tools/mind/pack.cpp; nobody told them to surround you.
const FH := 0.9076     # half of what you can see, as an angle
static var net := {}
static func wake() -> void:
	if not net.is_empty(): return
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/pack.json")); net = {"i": int(j.i), "h": int(j.h), "w": j.w.map(func(v): return PackedFloat32Array(v))}
static func run(x: PackedFloat32Array) -> PackedFloat32Array:
	var ni: int = net.i; var nh: int = net.h; var w: Array = net.w; var h := PackedFloat32Array(); h.resize(nh); var g := h.duplicate(); var o := PackedFloat32Array([0.0, 0.0, 0.0]); var a: PackedFloat32Array = w[0]; var c: PackedFloat32Array = w[1]; var k := 0
	for j in nh:
		var s := c[j]; for i in ni: s += a[k] * x[i]; k += 1
		h[j] = tanh(s)
	a = w[2]; c = w[3]; k = 0
	for j in nh:
		var s := c[j]; for i in nh: s += a[k] * h[i]; k += 1
		g[j] = tanh(s)
	a = w[4]; c = w[5]; var d: PackedFloat32Array = w[6]; k = 0
	for j in 3:
		var s := c[j]; for i in nh: s += a[k] * g[i]; k += 1
		for i in ni: s += d[j * ni + i] * x[i]
		o[j] = s
	return o
# ---------------------------------------------------------------- what they have noticed about you
var look := 0.0            # which way you are facing
var head := 0.0            # which way you are going
var turn := 0.0            # how fast you are turning round
var v := 0.0
var last := Vector3.ZERO
var watch := PackedFloat32Array([0.25, 0.25, 0.25, 0.25, 0.25, 0.25, 0.25, 0.25])   # how much of the time you look each way, ahead first and then round
func study(dt: float) -> void:
	var P: Node = Game.player; var c: Camera3D = P.get_viewport().get_camera_3d(); var f := -c.global_basis.z; var l := atan2(f.x, f.z); turn = lerpf(turn, wrapf(l - look, -PI, PI) / maxf(dt, 0.001), 0.3); look = l; var go: Vector3 = (P.global_position - last) / maxf(dt, 0.001); last = P.global_position; go.y = 0.0
	if go.length() < 9.0: v = lerpf(v, go.length(), 1.0 - exp(-dt * 8.0))   # not when you have been put somewhere
	if go.length() > 0.4 and go.length() < 9.0: head = lerp_angle(head, atan2(go.x, go.z), 1.0 - exp(-dt * 4.0))
	for k in 8: watch[k] += ((1.0 if absf(wrapf(k * PI / 4.0 + head - look, -PI, PI)) < FH else 0.0) - watch[k]) * dt / 14.0
## Which way this one wants to go, and how badly (0 to 1).  at: where they all are, i: which one this is.
func step(at: PackedVector3Array, i: int, you: Vector3, since: float, mine: float, deer: bool) -> Vector3:
	wake(); var n := at.size(); var me := at[i]; var to := Vector2(you.x - me.x, you.z - me.z); var R := maxf(0.05, to.length()); var f := to / R; var tb := atan2(-to.x, -to.y); var rel := wrapf(tb - look, -PI, PI); var sd := 1.0 if rel >= 0.0 else -1.0; var side := Vector2(-f.y, f.x) * sd
	var bd := 1e9; var o := Vector2.ZERO; var gp := PI; var gm := PI; var close := 0
	for j in n:
		var q := at[j]; var dx := Vector2(q.x - you.x, q.z - you.z); var r := dx.length(); if r < 8.0: close += 1
		if j == i: continue
		var e := Vector2(q.x - me.x, q.z - me.z); var l := e.length_squared(); if l < bd: bd = l; o = e
		if r < 14.0:
			var g := wrapf(atan2(dx.x, dx.y) - tb, -PI, PI) * sd
			if g > 0.0: gp = minf(gp, g)
			else: gm = minf(gm, -g)
	var ph := wrapf(tb - head, -PI, PI); var k := posmod(roundi(ph / (PI / 4.0)), 8); var seen := absf(rel) < FH and R < 24.0 or R < 1.2
	var x := PackedFloat32Array([cos(rel), absf(sin(rel)), R / 20.0, exp(-R / 3.0), v / 5.0, cos(ph), sin(ph) * sd, turn * sd / 4.0, float(seen), tanh(since / 3.0), clampf(o.dot(f) / 5.0, -2.0, 2.0), clampf(o.dot(side) / 5.0, -2.0, 2.0), gp / PI, gm / PI, float(close) / n, float(deer), watch[k], watch[posmod(k + int(sd), 8)], mine - 1.0])
	var z := run(x); var m := f * tanh(z[1]) + side * tanh(z[0]); m = m / maxf(0.3, m.length()) / (1.0 + exp(-clampf(z[2] + 2.0, -20.0, 20.0))); return Vector3(m.x, 0.0, m.y)
