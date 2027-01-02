class_name MindMap
extends Control
## The inside of its head, drawn: what it heard, where it thought you were, and the way it came.
## Nothing here is made up for show. The rings are noises it really picked up, and the glow is what its network made of them.
const PLAN := [
	[[-5.76, 3.5, -3.51, 3.08, "cellar"], [0.75, 6.44, -3.51, 2.91, "listening room"]],
	[[-5.76, 0.45, 1.3, 5.26, "front room"], [-2.14, 0.45, -3.51, 1.18, "hall"], [-5.76, -2.26, -3.51, 1.18, "study"], [0.75, 6.46, -3.51, 2.91, "den"], [3.32, 8.23, -9.73, -3.99, "kitchen"], [6.8, 8.4, -3.67, -0.85, "side door"], [0.75, 6.46, 3.25, 5.6, "porch"]],
	[[-5.76, -2.26, 1.3, 5.26, "your room"], [-2.14, 0.45, -3.51, 5.26, "landing"], [-5.76, -2.26, -3.51, 1.18, "their room"], [0.75, 3.64, -3.51, -0.2, "sewing room"], [0.75, 3.64, -0.08, 2.91, "bathroom"], [3.76, 6.46, -3.51, 2.91, "spare room"], [0.75, 6.46, 3.25, 5.6, "balcony"]],
	[[-5.76, 6.46, -3.51, 5.26, "attic"]]]
const SAID := {"step": "You walked", "run": "You ran", "creak": "A floorboard", "breath": "You breathed", "gasp": "You gasped", "door": "A door", "drawer": "A drawer", "battery": "You changed the batteries", "alarm": "The clock", "tv": "The television", "wings": "The birds going up", "ring": "The telephone", "chime": "The chimes", "drop": "Something landed", "tap": "The tap", "switch": "A switch", "chair": "A chair", "glass": "Glass", "knock": "A knock"}
var K: Dictionary = {}       # the recording it is showing
var live: Node = null        # or the thing itself, while it hunts
var at := 0.0
var t0 := 0.0
var t1 := 1.0
var lv := 1
var note := ""
var f1: Font = load("res://assets/fonts/uib.ttf")
var f2: Font = load("res://assets/fonts/title.ttf") if ResourceLoader.exists("res://assets/fonts/title.ttf") else load("res://assets/fonts/uib.ttf")
func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; set_anchors_preset(Control.PRESET_FULL_RECT)
static func level(y: float) -> int: return clampi(roundi((y + 2.1) / 2.7), 0, 3)
static func room(p: Vector3) -> String:
	var b := "the yard"; var l := level(p.y); for r in PLAN[l]: if p.x > r[0] - 0.2 and p.x < r[1] + 0.2 and p.z > r[2] - 0.2 and p.z < r[3] + 0.2: b = r[4]; break
	return b
## Plays back the end of a hunt. Returns when it is over, or when you tap.
func replay(k: Dictionary) -> void:
	K = k; lv = level(k.you.y) if k.zone != "yard" else -1; t1 = k.end; t0 = maxf(k.start, t1 - 26.0); modulate.a = 0.0; visible = true; var said: String = k.get("last", ""); note = ""
	var t := 0.0; var T := 5.6; tap = false
	while t < T + 3.2 and not tap:
		var dt := get_process_delta_time() if not Game.test else 1.0
		t += dt; modulate.a = minf(1.0, t * 2.5) * clampf((T + 3.2 - t) * 2.5, 0.0, 1.0); at = lerpf(t0, t1, clampf((t - 0.5) / (T - 0.5), 0.0, 1.0)); if t > T: note = said
		queue_redraw(); await get_tree().process_frame; if t < 0.8: tap = false
	visible = false; K = {}
var tap := false
func _input(e: InputEvent) -> void:
	if not K.is_empty() and (e is InputEventScreenTouch or e is InputEventMouseButton or e is InputEventKey or e is InputEventJoypadButton) and e.is_pressed(): tap = true
func _process(_d: float) -> void: if live and visible: queue_redraw()
func _draw() -> void:
	if live: _live()
	elif not K.is_empty(): _past()
func _frame(box: Rect2, l: int, names := false) -> Callable:   # draws the plan of one floor, and gives back the way from metres to the screen
	var x0 := 99.0; var x1 := -99.0; var z0 := 99.0; var z1 := -99.0
	if l >= 0: for r in PLAN[l]: x0 = minf(x0, r[0] - 0.5); x1 = maxf(x1, r[1] + 0.5); z0 = minf(z0, r[2] - 0.5); z1 = maxf(z1, r[3] + 0.5)
	if l < 0: x0 = -26.0; x1 = 26.0; z0 = -16.0; z1 = 36.0
	var s := minf(box.size.x / (x1 - x0), box.size.y / (z1 - z0)); var c := box.get_center(); var m := Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5); var to := func(p: Vector3) -> Vector2: return c + (Vector2(p.x, p.z) - m) * s
	var line := Color(0.66, 0.67, 0.62, 0.62)
	if l < 0: for r in [[-6.1, 6.8, -3.85, 5.6], [3.2, 8.35, -9.85, -3.87], [-12.4, -4.8, 12.6, 20.2], [8.2, 18.3, -9.4, -4.0], [21.0, 28.5, 17.5, 27.0]]: draw_rect(Rect2(to.call(Vector3(r[0], 0, r[2])), Vector2(r[1] - r[0], r[3] - r[2]) * s), line, false, 1.5)
	else:
		for r in PLAN[l]: draw_rect(Rect2(to.call(Vector3(r[0], 0, r[2])), Vector2(r[1] - r[0], r[3] - r[2]) * s), line, false, 1.5)
		for k in Hush.N: if k.ends_with("D") and level(Hush.N[k][1]) == l: draw_circle(to.call(Vector3(Hush.N[k][0], 0, Hush.N[k][2])), 0.42 * s, Color(0, 0, 0, 1))
		if names: for r in PLAN[l]: var w: float = (r[1] - r[0]) * s; draw_string(f1, to.call(Vector3(r[0], 0, r[3])) + Vector2(0, -9), r[4], HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color(0.66, 0.67, 0.62, 0.34))
	return to
func _glow(to: Callable, X: PackedVector3Array, b: PackedFloat32Array, l: int, s: float) -> void:
	for i in b.size(): if (l < 0 or level(X[i].y) == l) and b[i] > 0.008: var a := clampf(sqrt(b[i]) * 1.5, 0.0, 1.0); var p: Vector2 = to.call(X[i]); for q in 3: draw_circle(p, (0.35 + 0.38 * q) * s * (0.5 + a), Color(0.86, 0.34, 0.16, a * [0.34, 0.16, 0.08][q]))
func _past() -> void:
	var v := size; draw_rect(Rect2(Vector2.ZERO, v), Color.BLACK); var box := Rect2(v.x * 0.37, v.y * 0.06, v.x * 0.58, v.y * 0.88); var to := _frame(box, lv, true); var s: float = (to.call(Vector3(1, 0, 0)) - to.call(Vector3.ZERO)).x
	var B: PackedFloat32Array = []; for q in K.mind: if q[0] <= at: B = q[1]
	if B.size(): _glow(to, K.X, B, lv, s)
	# where you went. It never saw this line
	var you: PackedVector2Array = []; for q in K.player: if q[0] >= t0 and q[0] <= at and (lv < 0 or level(q[1].y) == lv): you.append(to.call(q[1]))
	if you.size() > 1: draw_polyline(you, Color(0.80, 0.84, 0.86, 0.34), 2.0, true)
	var it: PackedVector2Array = []; for q in K.path: if q[0] >= t0 and q[0] <= at and (lv < 0 or level(q[1].y) == lv): it.append(to.call(q[1]))
	if it.size() > 1: draw_polyline(it, Color(0.84, 0.12, 0.07, 0.9), 3.0, true)
	if it.size(): draw_circle(it[-1], 7.0, Color(0.90, 0.13, 0.08))
	var rows: Array = []; var last := ""
	for e in K.ears:
		if e[0] < t0 or e[0] > at: continue
		var age: float = (at - e[0]) * 0.22; if lv < 0 or level(e[1].y) == lv: var p: Vector2 = to.call(e[1]); draw_arc(p, 5.0 + 46.0 * minf(1.0, age * 3.0) * (0.35 + e[2]), 0.0, TAU, 40, Color(0.95, 0.90, 0.74, clampf(1.0 - age * 1.6, 0.10, 0.9)), 2.0, true)
		var w: String = SAID.get(e[3], "A noise") + ", " + room(e[1]); if lv < 0: w = SAID.get(e[3], "A noise")
		if e.size() > 4 and e[4]: w += ". It knew better"
		if w != last: rows.append(w); last = w
	if you.size(): draw_arc(you[-1], 8.0, 0.0, TAU, 24, Color(0.86, 0.90, 0.92, 0.8), 2.0, true)
	draw_string(f2, Vector2(v.x * 0.055, v.y * 0.20), "What it heard", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(0.88, 0.85, 0.76)); var y := v.y * 0.30
	for r in rows.slice(-7): draw_string(f1, Vector2(v.x * 0.055, y), r, HORIZONTAL_ALIGNMENT_LEFT, v.x * 0.31, 22, Color(0.80, 0.78, 0.70, 0.9 if r == rows[-1] else 0.5)); y += 34.0
	if note != "": draw_multiline_string(f1, Vector2(v.x * 0.055, v.y * 0.74), note, HORIZONTAL_ALIGNMENT_LEFT, v.x * 0.28, 24, 4, Color(0.92, 0.42, 0.28))
const PLATE := Vector2(300, 246)
var spot := Vector2(44, 112)   # the HUD says where there is room for it
func _live() -> void:   # the small one in the corner, if you asked to see it
	if not is_instance_valid(live) or live.st == live.OFF or live.mind == null or Game.cine: return
	var m: Mind = live.mind; var l := level(Game.player.global_position.y) if live.zone != "yard" else -1; var box := Rect2(spot, PLATE); draw_rect(box.grow(8), Color(0, 0, 0, 0.78)); var to := _frame(Rect2(spot, PLATE - Vector2(0, 26)), l); var s: float = (to.call(Vector3(1, 0, 0)) - to.call(Vector3.ZERO)).x
	_glow(to, m.X, m.b, l, s)
	for e in live.ears: var age: float = live.clock - e[0]; if age < 3.0 and (l < 0 or level(e[1].y) == l): draw_arc(to.call(e[1]), 3.0 + 9.0 * age, 0.0, TAU, 24, Color(0.95, 0.90, 0.74, 0.8 * (1.0 - age / 3.0)), 1.6, true)
	if l < 0 or level(live.position.y) == l: var p: Vector2 = to.call(live.position); draw_circle(p, 4.5, Color(0.92, 0.14, 0.08)); var g: Vector2 = to.call(m.X[m.tgt]); if level(m.X[m.tgt].y) == l or l < 0: draw_line(p, g, Color(0.92, 0.14, 0.08, 0.4), 1.5, true)
	draw_arc(to.call(Game.player.global_position), 4.0, 0.0, TAU, 16, Color(0.86, 0.92, 0.95), 1.6, true)
	var st: String = {1: "looking", 2: "going there", 3: "listening", 4: "running", 6: "listening at a door"}.get(live.st, ""); draw_string(f1, box.position + Vector2(4, PLATE.y - 6), "%s%s" % [st, "  ·  " + ["cellar", "ground floor", "upstairs", "attic"][level(live.position.y)] if l >= 0 and level(live.position.y) != l else ""], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.85, 0.82, 0.74, 0.8))
