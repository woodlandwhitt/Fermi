class_name Hush
extends Node3D
## The Hush. Blind. It goes by sound, and it brings the silence with it.
enum {OFF, ROAM, SEEK, LISTEN, HUNT, KILL, LEAN}
var st := OFF
var an: AnimationPlayer
var g := AStar3D.new()
var names := {}
var path: PackedVector3Array = []
var heard := Vector3.ZERO
var heard_at := Vector3.ZERO
var leans := 0
var t := 0.0
var speed := 0.0
var yaw := 0.0
var zone := "house"       # house, cellar, yard, cave: where it is allowed to go
var indoors := true
var patience := 0.0
var bait := false         # something so loud it has to go and make it stop
var vis: Array = []
var stepd := 0.0
var wait_door := 0.0
var breath: AudioStreamPlayer3D
var mind: Mind            # the one it is using
var in_mind: Mind         # the floor plan of the house
var out_mind: Mind        # the yard
var cave_mind: Mind       # the big room under the ground
var cg := AStar3D.new()
var mt := 0.0
var still := 0.0
var lean_at := Vector3.ZERO
var lean_n := ""
var reflex := 0.0         # it heard you, right there. No need to think
var call_t := 30.0
var kills := 0            # how many times it has had you since the last checkpoint
var mask: PackedByteArray = []
var clock := 0.0          # everything below is kept so you can be shown it afterwards
var tape := {}            # the end of the last hunt: what it heard, what it thought, which way it came
var ears: Array = []
var went: Array = []
var you_went: Array = []
var thought: Array = []
var log_t := 0.0
var heed: Heed
var back_off := Vector3.ZERO
var jam := 0.0
var back_from := Vector3.ZERO
var gaze := Vector3.ZERO  # the place it is thinking about
var near_miss := ""
var mercy := 0            # how often it has had you in this chapter. It hears a little less each time
const LURE := ["drop", "tap", "switch", "knock", "chair", "drawer", "click", "bar", "wings"]
static var trust := {}    # of the last few noises like that, how many really were you
var hunch: Array = []     # noises it hasn't made up its mind about: what, where, when
func believe(what: String) -> float: var q: Array = trust.get(what, [2.0, 2.5]); return clampf(q[0] / q[1], 0.1, 1.0)
func _settle(p: Vector3) -> void:   # now it knows where you are. So was that you, or were you being clever?
	for h in hunch:
		if clock - h[2] > 16.0: continue
		var q: Array = trust.get(h[0], [2.0, 2.5]); trust[h[0]] = [q[0] * 0.85 + float(Vector2(p.x - h[1].x, p.z - h[1].z).length() < 4.0 and absf(p.y - h[1].y) < 1.8), q[1] * 0.85 + 1.0]
	hunch.clear()
## The roots have told it something.
func tell(p: Vector3) -> void:
	if st in [OFF, KILL] or mind == null: return
	heard_at = p; heed.jerk = 1.0; mind.hear(p, 0.85); if st == LISTEN: t = minf(t, 0.4)
signal caught
signal called             # it has decided to try your own voice
const N := {"porch": [-2.8, 0.42, 6.4], "froD": [-2.8, 0.5, 5.0], "fro": [-2.9, 0.5, 3.5], "foot": [-1.3, 0.5, 2.5], "halD": [-0.38, 0.5, 1.5], "halM": [-0.45, 0.5, -0.4], "halB": [-0.6, 0.5, -2.95],
	"stuD": [-2.2, 0.5, -2.98], "stu": [-3.2, 0.5, -2.7], "stu2": [-3.35, 0.5, -0.6], "stu3": [-3.35, 0.5, 0.55], "bed2": [-4.1, 0.5, 0.85], "bedD": [-4.15, 0.5, 1.3], "fro2": [-4.1, 0.5, 1.95],
	"gatD": [0.6, 0.5, 2.1], "den": [1.7, 0.5, 1.9], "den2": [2.2, 0.5, -0.4], "den3": [2.3, 0.5, -2.2], "hdeD": [0.6, 0.5, -2.3], "den5": [4.6, 0.5, -2.5], "kitD": [5.0, 0.5, -3.45], "kit2": [5.0, 0.18, -4.35], "kit": [5.0, 0.18, -4.75], "kitS": [7.15, 0.18, -5.1], "kitN": [7.15, 0.18, -7.7], "kitP": [6.1, 0.18, -7.95], "reaD": [3.9, 0.18, -4.78], "mu2": [7.55, 0.18, -4.5], "mudD": [7.62, 0.18, -3.77], "mud": [7.6, 0.18, -2.1],
	"sB2": [-1.68, 0.5, 1.9], "sA2": [-1.68, 0.5, 1.15], "sT2": [-1.68, 3.42, -2.35], "top": [-1.6, 3.42, -2.95], "lanB": [-0.6, 3.42, -2.62], "lanM": [-0.6, 3.42, -0.5], "lan2": [-0.78, 3.42, 1.25], "lanF": [-1.2, 3.42, 2.3], "lanW": [-1.3, 3.42, 4.2], "lnA2": [-0.9, 3.42, 4.92], "nelD": [-2.2, 3.42, 2.6], "nel": [-3.1, 3.42, 3.2], "parD": [-2.2, 3.42, -2.98], "par": [-3.2, 3.42, -2.5], "par3": [-3.1, 3.42, -0.3], "sewD": [0.6, 3.42, -2.6], "sew": [1.5, 3.42, -1.9], "sew2": [3.0, 3.42, -1.75], "spaD": [3.7, 3.42, -2.56], "spa": [4.7, 3.42, -2.0], "spa3": [4.75, 3.42, 0.9], "batD": [0.6, 3.42, 0.35], "bat": [1.55, 3.42, 0.62],
	"aB2": [0.03, 3.42, 4.95], "aS2": [0.03, 3.42, 4.45], "aT2": [0.03, 6.07, 1.35], "att": [0.03, 6.07, 0.7], "atW": [-1.5, 6.07, 0.0], "atE": [3.2, 6.07, 0.6],
	"cT2": [-1.68, 0.5, -2.9], "cS2": [-1.68, 0.5, -2.35], "cB2": [-1.68, -2.1, 1.15], "ceF": [-1.6, -2.1, 2.1], "ceM": [-0.6, -2.1, 2.0], "ceB": [-0.55, -2.1, -2.55], "ceW": [-2.9, -2.1, 3.3], "ceS": [-3.6, -2.1, -0.6], "lisD": [0.6, -2.1, -2.5], "lis": [1.8, -2.1, -2.2], "liA2": [2.6, -2.1, -1.0], "lisE": [4.6, -2.1, -0.6], "lisS": [4.6, -2.1, 1.4], "hatD": [4.8, -2.1, 2.6], "haB2": [4.8, -2.1, 3.2], "haC2": [4.8, -1.6, 4.1], "hatT": [5.2, -1.6, 5.4]}
const E := "porch froD froD fro fro foot foot halD halD halM halM halB halB stuD stuD stu stu stu2 stu2 stu3 stu3 bed2 bed2 bedD bedD fro2 fro2 fro foot gatD gatD den den den2 den2 den3 den3 hdeD hdeD halB den3 den5 den5 kitD kitD kit2 kit2 kit kit reaD kit kitS kitS kitN kitN kitP kitS mu2 kit mu2 mu2 mudD mudD mud foot sB2 sB2 sA2 sA2 sT2 sT2 top top lanB lanB lanM lanM lan2 lan2 lanF lanF lanW lanF nelD nelD nel top parD parD par par par3 lanB sewD sewD sew sew sew2 sew2 spaD spaD spa spa spa3 lanM batD batD bat lanW lnA2 lnA2 aB2 aB2 aS2 aS2 aT2 aT2 att att atW att atE halB cT2 cT2 cS2 cS2 cB2 cB2 ceF ceF ceM ceM ceB ceF ceW ceW ceS ceB lisD lisD lis lis liA2 liA2 lisE lisE lisS lisS hatD hatD haB2 haB2 haC2 haC2 hatT"
func _ready() -> void:
	var m: Node3D = load("res://assets/creatures/hush.glb").instantiate(); add_child(m); an = m.find_children("*", "AnimationPlayer", true, false)[0]; var mt := Mats.creature("hush_d.jpg", "hush_n.jpg", Color(0.60, 0.60, 0.62), 0.36, 0.75, 0.0, 9.0)
	for o in m.find_children("*", "MeshInstance3D", true, false): o.material_override = mt; o.extra_cull_margin = 2.0; vis.append(o)
	var ga: Animation = an.get_animation("grab"); for i in ga.get_track_count(): if String(ga.track_get_path(i)).ends_with(":head") and ga.track_get_type(i) == Animation.TYPE_ROTATION_3D: ga.track_set_enabled(i, false)
	for a in an.get_animation_list(): if not a in ["grab", "shh"]: an.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	an.playback_default_blend_time = 0.35; var i := 0
	for k in N: names[k] = i; g.add_point(i, Vector3(N[k][0], N[k][1], N[k][2])); i += 1
	var e := E.split(" "); for j in range(0, e.size(), 2): g.connect_points(names[e[j]], names[e[j + 1]])
	var bd := AnimatableBody3D.new(); bd.collision_layer = 16; bd.collision_mask = 0; bd.sync_to_physics = false; var cs := CollisionShape3D.new(); var cc := CapsuleShape3D.new(); cc.radius = 0.35; cc.height = 2.3; cs.shape = cc; cs.position.y = 1.2; bd.add_child(cs); add_child(bd)
	heed = Heed.new(); m.find_children("*", "Skeleton3D", true, false)[0].add_child(heed); heed.setup(["neck", "neck02", "head"]); breath = Snd.loop_at("hush_breath", self, -4.0, 7.0, "Hush"); breath.position.y = 1.6; breath.stream_paused = true; visible = false; Game.noise.connect(_on_noise); Game.player.hid.connect(func(n): if st != OFF and n != "": Mind.used(n))
func start(at: Vector3, z: String, state := ROAM) -> void:
	position = at; zone = z; st = state; visible = true; path = []; patience = 0.0; breath.stream_paused = false; an.play("idle_in"); t = 1.5; reflex = 0.0; bait = false; still = 0.0; call_t = randf_range(26.0, 40.0); mt = 0.3; clock = 0.0; ears.clear(); went.clear(); you_went.clear(); thought.clear(); near_miss = ""; heed.active = true; _wits(); reset_physics_interpolation()
func stop() -> void:
	if mind and st != OFF: mind.stop(); _settle(Game.player.global_position); mind.lesson(_where())
	st = OFF; visible = false; breath.stream_paused = true; Snd.hush_goal = 0.0; Snd.fear = 0.0
func allowed(p: Vector3) -> bool: return (p.y > -1.0 if zone == "house" else (p.y < 0.2 if zone == "cellar" else true))
## Gives it the plan of wherever it is, and an empty head.
func _wits() -> void:
	if zone == "yard" and out_mind == null: out_mind = Mind.new(); var q := _yard(); out_mind.setup(q[0], q[1], [])
	if zone != "yard" and in_mind == null: in_mind = Mind.new(); in_mind.setup(N, E.split(" "), Game.world.hides)
	if zone == "cave" and cave_mind == null:
		var J: Dictionary = Game.world.cave.J; var q := {}; var e: PackedStringArray = J.edges.split(" "); var o := Cave.O; for k in J.net: q[k] = [J.net[k][0] + o.x, o.y - 5.3, J.net[k][2] + o.z]
		cave_mind = Mind.new(); cave_mind.setup(q, e, []); cg.clear(); for i in cave_mind.n: cg.add_point(i, cave_mind.X[i])
		for j in range(0, e.size(), 2): cg.connect_points(cave_mind.names.find(e[j]), cave_mind.names.find(e[j + 1]))
	if mind: mind.stop()
	mind = {"yard": out_mind, "cave": cave_mind}.get(zone, in_mind); mind.here = mind.nearest(position); mind.forget(); mind.heat = clampf({1: 0.6, 2: 0.55, 3: 0.45}.get(Game.chapter, 0.45) + 0.18 * kills, 0.35, 1.3); mask.resize(mind.n)
	for i in mind.n: mask[i] = 1 if allowed(mind.X[i]) and not mind.names[i] in ["porch", "hatT", "haC2", "haB2"] and not (mind.names[i].ends_with("D") or mind.names[i].ends_with("2")) else 0
	mind.ok = mask
func _where() -> int:   # where you really were. Only ever asked when it is over
	var P: Node = Game.player; if P == null or mind == null: return -1
	if P.hide_n != "": return mind.id(P.hide_n)
	return mind.nearest(P.global_position)
## The yard, as a net of places it can walk between without going through anything.
func _yard() -> Array:
	var W: Node = Game.world; var sp: PhysicsDirectSpaceState3D = W.get_world_3d().direct_space_state; var pts := {}; var ed: PackedStringArray = []; var c := CapsuleShape3D.new(); c.radius = 0.42; c.height = 1.7; var q := PhysicsShapeQueryParameters3D.new(); q.shape = c; q.collision_mask = 1; var at := {}
	var free := func(p: Vector3) -> bool: q.transform = Transform3D(Basis(), p + Vector3(0, 1.45, 0)); return sp.intersect_shape(q, 1).is_empty()
	for i in range(-5, 5): for j in range(-3, 8):
		var p: Vector3 = W.on(i * 5.0 + 0.6, j * 5.0); for o in [Vector2.ZERO, Vector2(1.3, 0), Vector2(-1.3, 0), Vector2(0, 1.3), Vector2(0, -1.3)]: var r: Vector3 = W.on(p.x + o.x, p.z + o.y); if W.space_at(r + Vector3(0, 0.8, 0)) in ["yard", "woods"] and free.call(r): at[Vector2i(i, j)] = r; break
	for k in at:
		for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
			if not at.has(k + d): continue
			var a: Vector3 = at[k]; var b: Vector3 = at[k + d]; var ok := true; for s in range(1, 9): var m := a.lerp(b, s / 9.0); if not free.call(W.on(m.x, m.z)): ok = false; break
			if ok: ed.append("y%d_%d" % [k.x, k.y]); ed.append("y%d_%d" % [k.x + d.x, k.y + d.y])
	for k in at: var n := "y%d_%d" % [k.x, k.y]; if n in ed: pts[n] = [at[k].x, at[k].y, at[k].z]
	yg.clear(); var ix := {}; for n in pts: ix[n] = ix.size(); yg.add_point(ix[n], Vector3(pts[n][0], pts[n][1], pts[n][2]))
	for j in range(0, ed.size(), 2): yg.connect_points(ix[ed[j]], ix[ed[j + 1]])
	return [pts, ed]
var yg := AStar3D.new()
func _on_noise(p: Vector3, reach: float, what: String) -> void:
	if st in [OFF, KILL] or mind == null: return
	var d := position.distance_to(p); if absf(position.y - p.y) > 1.8: d += 3.5
	reach *= {LISTEN: 1.45, LEAN: 2.1, HUNT: 0.65}.get(st, 1.0) * (1.0 - 0.10 * minf(mercy, 4) if not Game.hard else 1.3); if d > reach: return
	if what in ["alarm", "tv", "ring", "chime"]:   # it can't bear it. It has to go and make it stop
		ears.append([clock, p, 1.0, what]); heard = p if zone != "house" or p.y > -0.6 else Vector3(-1.4, 0.5, -2.95); bait = true; patience = 14.0; if st != SEEK: path = []
		st = SEEK; return
	if Game.player.among and p.distance_to(Game.player.global_position) < 1.5 and reach < 6.0: return   # one of them
	var you: bool = what in ["step", "breath", "gasp", "creak", "heart"]
	if you and st == LEAN and Game.player.hidden and Game.player.hide_n == lean_n: kill(); return
	if you and d < 2.4 or what in ["gasp", "step"] and d < reach * 0.4:
		heard = p; reflex = 2.6; bait = false
		if st != HUNT: st = HUNT; path = []; Snd.at("scrape_%d" % (randi() % 4), global_position + Vector3.UP * 2, 2.0, 26.0, 0.7)
	var loud := clampf(1.0 - d / maxf(reach, 0.1), 0.0, 1.0); var w := believe(what) if what in LURE else 1.0; ears.append([clock, p, loud, "run" if what == "step" and reach > 9.0 else what, w < 0.36]); if ears.size() > 160: ears.pop_front()
	heed.jerk = 1.0
	if you: _settle(p)
	elif what in LURE and (hunch.is_empty() or hunch[-1][1].distance_to(p) > 1.0): hunch.append([what, p, clock])
	if w < 0.36:   # you have done that too often. It stops, and listens for the other thing: you, somewhere else
		if st in [ROAM, SEEK]: st = LISTEN; t = 3.4; path = []; if not Game.flag("said_n174"): get_tree().create_timer(4.0).timeout.connect(func(): if st != OFF and Snd.talking <= 0.0 and position.distance_to(Game.player.global_position) > 4.0: Game.world.once("n174"))
		return
	heard_at = p; mind.hear(p + Vector3(randfn(0.0, 1.0), 0.0, randfn(0.0, 1.0)) * 0.10 * d, loud * w)
func route(to: Vector3) -> void:
	var G: AStar3D = yg if zone == "yard" else (cg if zone == "cave" else g); var a := G.get_closest_point(position); var b := G.get_closest_point(to); path = G.get_point_path(a, b)
	if path.size() > 1 and position.distance_to(path[1]) < path[0].distance_to(path[1]): path.remove_at(0)
	if path.size() and absf(to.y - path[-1].y) < 0.9 and path[-1].distance_to(to) < 3.0: path.append(Vector3(to.x, path[-1].y, to.z))
## It has made up its mind.
func _decide() -> void:
	if bait or reflex > 0.0 or st in [KILL, LEAN]: return
	var i: int = mind.tgt; var to: Vector3 = mind.X[mind.out[i]]
	if mind.pace == 0 and not (i >= mind.n0 and not mind.there()): st = LISTEN; t = 1.6; path = []; return
	st = HUNT if mind.pace == 2 and mind.since < 2.5 and position.distance_to(heard_at) < 7.5 else (SEEK if mind.since < 12.0 else ROAM)   # it only runs at what it can hear close by. The rest of the time it has all night
	if i >= mind.n0 and mind.here == mind.out[i] and position.distance_to(to) < 0.5: _lean(i); return
	if path.is_empty() or path[-1].distance_to(to) > 0.6: route(to)
func _lean(i: int) -> void:   # it puts its head to the door of the place where you might be
	leans += 1; st = LEAN; path = []; lean_n = mind.names[i].substr(5); lean_at = mind.X[i]; t = clampf(2.8 + 7.0 * mind.b[i], 3.0, 6.6); still = 0.0; Snd.at("creak_long", position, -4.0, 14.0, 0.7)
func _physics_process(dt: float) -> void:
	if st == OFF: return
	var p: Node3D = Game.player; var pp := p.global_position; var d := position.distance_to(pp); var dv := d + (4.0 if absf(position.y - pp.y) > 1.8 else 0.0)
	Snd.hush_goal = smoothstep({"yard": 24.0, "cave": 10.0}.get(zone, 17.0), 3.2 if zone != "cave" else 2.2, dv); Snd.fear = smoothstep(9.0, 2.0, dv)
	if st == KILL: return
	t -= dt; patience -= dt; reflex -= dt; mt -= dt; call_t -= dt; indoors = Game.world.inside(position + Vector3(0, 0.6, 0)); var sp := 0.0
	still = still + dt if speed < 0.2 else 0.0; var was := mind.here; mind.here = mind.nearest(position); mind.still = still if mind.here == mind.out[mind.tgt] else 0.0; if was != mind.here or still > 0.6: mind.stood(mind.here, 2.1 if zone != "yard" else 4.0)
	if mt < 0.0: mt = Mind.DT; mind.think(Snd.cover)
	if mind.ready_(): _decide()
	clock += dt; log_t -= dt
	if log_t < 0.0:
		log_t = 0.25; went.append([clock, position, st]); you_went.append([clock, pp]); var bi := 0; for i in mind.n: if mind.b[i] > mind.b[bi]: bi = i
		thought.append([clock, mind.b]); gaze = heard_at if mind.since < 2.5 else mind.X[bi]
		for a: Array in [went, you_went, thought]: if a.size() > 200: a.pop_front()
	# its head goes where its thoughts are, and the rest of it follows when it has decided
	var gz := gaze - position; var sure: bool = mind.since < 2.5 or mind.sure > 0.10; heed.want = wrapf(atan2(gz.x, gz.z) - yaw, -PI, PI) if sure and Vector2(gz.x, gz.z).length() > 0.7 else 0.55 * sin(clock * 0.7) * sin(clock * 0.31); heed.tilt = 0.34 * sin(clock * 0.9) if st in [LISTEN, LEAN] else 0.06 * sin(clock * 0.5)
	if near_miss != "" and d > 6.5 and Snd.talking <= 0.0: Game.world.once("n170" if near_miss == "again" and not Game.flag("said_n170") else "n171"); near_miss = ""
	match st:
		ROAM: sp = 1.05 if indoors else 1.7
		SEEK:
			sp = 1.55 if indoors else 2.4
			if bait:
				if path.is_empty():
					if Vector2(position.x - heard.x, position.z - heard.z).length() < 1.4 and absf(position.y - heard.y) < 1.5 or patience <= 0.0: bait = false; st = LISTEN; t = 3.5
					else: route(heard)
		LISTEN: _play("listen"); if t < 0.0: st = ROAM
		HUNT:
			sp = 4.3 if indoors else 5.6
			if path.is_empty():
				if reflex <= 0.0: st = LISTEN; t = 2.2
				elif Vector2(position.x - heard.x, position.z - heard.z).length() > 0.8: route(heard)
		LEAN:
			_play("listen", 0.6); yaw = lerp_angle(yaw, atan2(lean_at.x - position.x, lean_at.z - position.z), 1.0 - exp(-dt * 4.0)); var to := mind.X[mind.out[mind.tgt]].lerp(lean_at, 0.34); to.y = position.y; position = position.lerp(to, 1.0 - exp(-dt * 1.6))
			if t < 0.0: if p.hidden and p.hide_n == lean_n: near_miss = "again" if float(Mind.liked.get(lean_n, 0.0)) > 1.7 else "once"
			if t < 0.0: mind.seen[mind.id(lean_n)] = 1.0; st = ROAM; mt = 0.0; position = Vector3(position.x, mind.X[mind.here].y if zone != "yard" else position.y, position.z)
	if p.among:   # it has come to a lot of people standing still, and it can't tell which of them it heard
		if st == HUNT and d < 2.4: st = LISTEN; t = 3.6; reflex = 0.0; path = []; mind.stood(mind.here, 4.0)
		if d < 0.95: var aw := (position - pp) * Vector3(1, 0, 1); position += aw.normalized() * (0.95 - d)
	elif st == HUNT and d < 1.55 and absf(position.y - pp.y) < 1.3 and (not p.hidden or reflex > 0.0): kill(); return
	elif d < 0.62 and absf(position.y - pp.y) < 1.2 and not p.hidden: kill(); return   # you let it walk into you
	if call_t < 0.0: call_t = randf_range(40.0, 70.0); if zone == "house" and st in [ROAM, LISTEN] and mind.since > 15.0 and mind.sure < 0.25 and d > 5.0: called.emit()
	if not path.is_empty() and sp > 0.0:
		var to := path[0]; var v := to - position; var h := Vector2(v.x, v.z).length()
		if wait_door > 0.0:
			wait_door -= dt; sp = 0.0
			if back_off.length() > 0.05 and position.distance_to(back_from) < 0.75: position += back_off.normalized() * dt * (0.75 if st != HUNT else 2.6)
		else:
			back_from = position; for k in Game.world.doors: var o: Door = Game.world.doors[k]; if not o.is_open and o.visible and position.distance_to(o.global_position) < 2.2 and position.distance_to(o.middle()) < 1.6 and Vector2(to.x - o.middle().x, to.z - o.middle().z).length() < 0.95 and absf(o.global_position.y - position.y) < 1.0 and zone != "yard": if o.lock == "" or o.lock == "housekey": o.lock = ""; o.toggle(st != HUNT, false, true, st == HUNT); wait_door = 0.30 if st == HUNT else 1.45; back_off = (position - o.middle()) * Vector3(1, 0, 1) if o.in_way(position) else Vector3.ZERO   # it waits for the door to finish, and stands back if it opens this way
		speed = lerpf(speed, sp, dt * 3.0); if h < 0.12: position = Vector3(to.x, to.y, to.z); path.remove_at(0)
		else:
			var q := speed * dt / h; var np := position + v * minf(q, 1.0)
			if zone == "yard":   # the last stretch, off the paths it knows, it has to feel its way
				var sq: Vector3 = Game.world.squeeze(position, np, 0.3); jam = jam + dt if sq.distance_to(position) < np.distance_to(position) * 0.3 else 0.0; np = sq
			position = np; yaw = lerp_angle(yaw, atan2(v.x, v.z), 1.0 - exp(-dt * 5.0))
		if jam > 0.7: jam = 0.0; path = []
		if zone == "yard": position.y = Game.world.ground(position.x, position.z)
		elif zone == "cave" and Game.world.cave: position.y = Game.world.cave.ground(position.x, position.z)
		stepd += speed * dt
		if stepd > (1.0 if indoors else 1.4):
			stepd = 0.0; Snd.at(["bone_%d" % (randi() % 6), "creak_%d" % (randi() % 6)].pick_random() if indoors else (("step_water_%d" % (randi() % 4) if Game.world.cave.wet(position) else "bone_%d" % (randi() % 6)) if zone == "cave" else "step_leaves_%d" % (randi() % 7)), position, -9.0 if st != HUNT else -1.0, 14.0, randf_range(0.5, 0.75), "Hush")
	else: speed = lerpf(speed, 0.0, dt * 5.0)
	rotation.y = yaw; if zone == "cave": indoors = false   # there is room to stand up
	if not st in [LISTEN, LEAN]: _play(("charge" if st == HUNT else ("walk_in" if indoors or zone == "cellar" else "walk_out")) if speed > 0.25 else ("idle_in" if indoors else "idle_out"), clampf(speed / (1.25 if st != HUNT else 3.4), 0.55, 1.9) if speed > 0.25 else 1.0)
func _play(a: String, s := 1.0) -> void:
	if an.current_animation != a: an.play(a)
	an.speed_scale = s
func kill() -> void:
	_settle(Game.player.global_position); _keep(); kills += 1; mind.stop(); mind.lesson(_where(), 0.05); if Game.player.hide_n != "": Mind.used(Game.player.hide_n, 1.5); Mind.remember()
	st = KILL; path = []; an.speed_scale = 1.15; Snd.hush = 0.0; Snd.hush_goal = 0.0; caught.emit()
## Everything that led to this, for the screen that shows you.
func _keep() -> void:
	var P: Node = Game.player; var w := _where(); var s := 0.0; for i in mind.n: if i == w or (absf(mind.X[i].y - P.global_position.y) < 1.5 and mind.X[i].distance_to(P.global_position) < 2.6): s += mind.b[i]
	var pc := clampi(roundi(s * 100.0), 1, 99); var h: String = P.hide_n; var l := "It was %d%% sure you were there." % pc
	if h != "": l = "You've hidden there before. It went straight to it." if float(Mind.liked.get(h, 0.0)) > 1.7 else "It was %d%% sure. Then it heard you breathe." % pc
	elif ears.is_empty() or clock - ears[-1][0] > 6.0: l = "It didn't hear you at all. You let it walk into you."
	tape = {"path": went.duplicate(), "player": you_went.duplicate(), "ears": ears.duplicate(), "mind": thought.duplicate(), "X": mind.X, "you": P.global_position, "zone": zone, "start": maxf(0.0, clock - 45.0), "end": clock, "last": l}
var prey: Camera3D
var reach := 0.0
func pounce(cam: Camera3D) -> void:   # fills the frame, ear first
	prey = cam; reach = 1.7; heed.active = false; visible = true; an.play("grab", 0.0); an.seek(0.2, true); an.speed_scale = 1.25; _loom(0.0); reset_physics_interpolation()
func _loom(dt: float) -> void:   # hold the open side of its head right in front of the eye
	var f := -prey.global_basis.z; f.y = 0; f = f.normalized(); yaw = atan2(-f.x, -f.z); rotation.y = yaw; reach = lerpf(reach, 0.62, 1.0 - exp(-dt * 9.0)); var sk: Skeleton3D = find_children("*", "Skeleton3D", true, false)[0]; var hp: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head")).origin
	position += prey.global_position + f * reach + Vector3(0, -0.13, 0) - hp
	# the neck does whatever it has to; the ear faces you
	var bi := sk.find_bone("head"); var to := (prey.global_position - (hp + (prey.global_position + f * reach + Vector3(0, -0.13, 0) - hp) + Vector3(0, 0.08, 0))).normalized(); var x := Vector3.UP.cross(to).normalized(); var D := Basis(x, to.cross(x), to) * Basis(Vector3(0, 0, 1), sin(Time.get_ticks_msec() * 0.047) * 0.16) * Basis(Vector3(1, 0, 0), sin(Time.get_ticks_msec() * 0.031) * 0.10)
	var want := global_basis.inverse() * D * sk.get_bone_global_rest(bi).basis.orthonormalized(); sk.set_bone_pose_rotation(bi, (sk.get_bone_global_pose(sk.get_bone_parent(bi)).basis.orthonormalized().inverse() * want).get_rotation_quaternion()); reset_physics_interpolation()
func _process(dt: float) -> void:
	if prey and is_instance_valid(prey) and visible and an.current_animation == "grab": _loom(dt)
	elif prey: prey = null
