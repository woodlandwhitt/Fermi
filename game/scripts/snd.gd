extends Node
## Everything you hear. The wind breathes in gusts, rooms have their own reverb, and the Hush takes it all away.
var mute := false         # for tests that run forty times too fast for the mixer to keep up with
var beds := {}
var cache := {}
var space := "yard"
var wind := 0.3          # what the wind is doing now, 0 to 1
var cover := 0.3         # how well it hides you
var gust_t := 0.0
var gusting := false
var wind_t := 0.0
var wind_max := 1.0
var hush := 0.0          # 0 normal, 1 the world has gone silent
var hush_goal := 0.0
var day := 0.0
var shelter := 0.0       # falling water, which hides you the way wind does
var own_heart := false   # the chapter beats it by hand
var still := false       # story moments that hold the wind down
var own_still := false
var insects := 1.0
var fear := 0.0
var voice: AudioStreamPlayer
var voice3: AudioStreamPlayer3D
var talking := 0.0
var lpw: AudioEffectLowPassFilter
var lps: AudioEffectLowPassFilter
var rev: AudioEffectReverb
var vrev: AudioEffectReverb
var creak_t := 9.0
var gone := {"day": 0.0, "wind": 0.0, "all": 0.0}   # sounds that have been taken away for good
var gone_ := {"day": 0.0, "wind": 0.0, "all": 0.0}  # and how far along that is
const ROOMS := {  # size, damping, wet, how much outdoor sound gets in (dB), how muffled it is (Hz)
	"yard": [0.5, 0.9, 0.05, 0.0, 20000.0], "field": [0.4, 0.95, 0.03, 0.0, 20000.0], "woods": [0.6, 0.85, 0.09, -1.0, 20000.0], "porch": [0.3, 0.7, 0.10, -2.0, 14000.0],
	"room": [0.36, 0.62, 0.15, -11.0, 1100.0], "hall": [0.52, 0.45, 0.22, -11.0, 1200.0], "bath": [0.3, 0.12, 0.34, -12.0, 1000.0], "closet": [0.1, 0.9, 0.08, -17.0, 600.0], "attic": [0.5, 0.75, 0.16, -6.0, 2600.0],
	"crawl": [0.4, 0.6, 0.2, -5.0, 2400.0], "cellar": [0.62, 0.3, 0.36, -20.0, 380.0], "barn": [0.88, 0.5, 0.33, -4.0, 5200.0], "stable": [0.6, 0.45, 0.26, -7.0, 2600.0], "shed": [0.4, 0.5, 0.2, -5.0, 3200.0], "padded": [0.02, 1.0, 0.0, -60.0, 300.0], "cave": [0.93, 0.34, 0.42, -90.0, 300.0]}
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["World", "SFX", "Voice", "Hush", "UI"]:
		AudioServer.add_bus(); var i := AudioServer.bus_count - 1; AudioServer.set_bus_name(i, b); AudioServer.set_bus_send(i, "Master")
	lpw = AudioEffectLowPassFilter.new(); lpw.cutoff_hz = 20000; AudioServer.add_bus_effect(1, lpw)
	lps = AudioEffectLowPassFilter.new(); lps.cutoff_hz = 20000; AudioServer.add_bus_effect(2, lps)
	rev = AudioEffectReverb.new(); rev.hipass = 0.12; rev.spread = 1.0; rev.predelay_msec = 22; AudioServer.add_bus_effect(2, rev)
	vrev = AudioEffectReverb.new(); vrev.hipass = 0.3; vrev.spread = 0.9; AudioServer.add_bus_effect(3, vrev)
	var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -0.6; AudioServer.add_bus_effect(0, lim)
	voice = AudioStreamPlayer.new(); voice.bus = "Voice"; add_child(voice)
	for n in ["wind_low", "wind_high", "wind_trees", "wind_grass", "crickets", "crickets_far", "day", "drone_a", "drone_b", "murmur", "corn_bed"]: _bed(n, "World")
	for n in ["pressure", "heart", "hush_breath", "breath", "hum_far", "tape", "cave", "under", "roar"]: _bed(n, "Hush")
	set_space("yard", true)
func _bed(n: String, bus: String) -> void:
	var p := AudioStreamPlayer.new(); p.stream = _load("loop/" + n, true); p.bus = bus; p.volume_db = -80; add_child(p); beds[n] = [p, -80.0, -80.0]
## Reads every sound effect now, behind the loading screen, so that nothing has to be fetched from the disk in the middle of a fright.
func ready_all() -> void:
	for f in ResourceLoader.list_directory("res://assets/audio/sfx"): if f.ends_with(".ogg"): _load("sfx/" + f.get_basename())
func _load(n: String, lp := false) -> AudioStream:
	if not cache.has(n):
		var p := "res://assets/audio/%s.ogg" % n
		if not ResourceLoader.exists(p): push_warning("no sound " + n); return null
		var s = load(p); if lp: s.loop = true
		cache[n] = s
	return cache[n]
func bed(n: String, db: float) -> void: beds[n][1] = db
func set_space(s: String, now := false) -> void:
	if s == space and not now: return
	space = s; var r: Array = ROOMS[s]; var t := create_tween().set_parallel(true); var d := 0.01 if now else 0.7
	for e in [rev, vrev]:
		t.tween_property(e, "room_size", r[0], d); t.tween_property(e, "damping", r[1], d); t.tween_property(e, "wet", r[2] * (0.7 if e == vrev else 1.0), d)
func outdoors() -> bool: return space in ["yard", "field", "woods", "porch"]
func _process(dt: float) -> void:
	gust_t -= dt
	if gust_t <= 0.0: gusting = not gusting; gust_t = randf_range(8.0, 14.0) if gusting else randf_range(6.5, 11.0)
	var g := (0.86 if gusting else 0.08) * wind_max
	if still: g = 0.02
	wind = move_toward(wind, g, dt * (0.42 if gusting else 0.34)); wind_t += dt * (0.5 + wind * 1.6)
	var wv: float = Game.world.wind_hold if Game.world and Game.world.wind_hold >= 0.0 else wind
	RenderingServer.global_shader_parameter_set("wind", wv); RenderingServer.global_shader_parameter_set("wind_t", wind_t)
	hush = move_toward(hush, hush_goal, dt * (0.55 if hush_goal > hush else 0.3))
	var r: Array = ROOMS[space]; var ins: float = r[3]; cover = clampf(wind * (1.0 if outdoors() else 0.8) * (1.0 - hush), 0.0, 1.0) if space != "cave" else shelter * (1.0 - hush)
	# the world goes quiet in layers: insects, then wind, then you
	var a := clampf(hush / 0.35, 0.0, 1.0); var b := clampf((hush - 0.25) / 0.45, 0.0, 1.0); var c := clampf((hush - 0.55) / 0.45, 0.0, 1.0)
	for k in gone: gone_[k] = move_toward(gone_[k], gone[k], dt * 2.2)
	var dk: float = lerpf(0.0, -50.0, a) - 70.0 * gone_.day; var wk: float = lerpf(0.0, -46.0, b) - 70.0 * gone_.wind
	bed("wind_low", lerpf(-22.0, -5.0, wind) + ins + wk); bed("wind_high", lerpf(-46.0, -9.0, wind * wind) + ins * 0.7 + wk)
	bed("wind_trees", (lerpf(-34.0, -9.0, wind) if outdoors() else -60.0) + wk); bed("wind_grass", (lerpf(-34.0, -13.0, wind) if outdoors() else -70.0) + wk)
	bed("corn_bed", (lerpf(-34.0, -10.0, wind) if space == "field" else -80.0) + wk)
	bed("crickets", (-15.0 - day * 60.0 + ins * 1.2 + dk + lerpf(-60.0, 0.0, insects))); bed("crickets_far", (-19.0 - day * 50.0 + ins + dk + lerpf(-60.0, 0.0, insects))); bed("day", -60.0 + day * 48.0 + ins + dk)
	bed("pressure", lerpf(-70.0, -4.0, pow(hush, 0.5))); bed("heart", -80.0 if own_heart else lerpf(-60.0, -8.0, clampf(maxf(fear, c), 0.0, 1.0))); bed("cave", -11.0 if space == "cave" and not own_still else -80.0)
	lpw.cutoff_hz = lerpf(r[4], 160.0, b); lps.cutoff_hz = lerpf(20000.0, 240.0, pow(c, 0.6)); AudioServer.set_bus_volume_db(2, lerpf(0.0, -24.0, c) - 70.0 * gone_.all)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(Game.sets.master, 0.0001))); AudioServer.set_bus_volume_db(3, linear_to_db(maxf(Game.sets.voice, 0.0001)))
	for k in beds:
		var e: Array = beds[k]; e[2] = lerpf(e[2], maxf(e[1], -80.0), 1.0 - exp(-dt * 3.2)); e[0].volume_db = e[2]
		if e[2] > -62.0 and not mute and not e[0].playing: e[0].play(randf() * 8.0)
		elif e[2] < -70.0 and e[0].playing: e[0].stop()
	if talking > 0.0: talking -= dt
	creak_t -= dt
	if creak_t < 0.0 and Game.player and not Game.cine and not Game.ruth and space != "cave":
		creak_t = randf_range(9.0, 24.0) / (0.6 + wind); var p: Vector3 = Game.player.global_position + Vector3(randf_range(-6, 6), randf_range(1, 4), randf_range(-6, 6))
		if space in ["room", "hall", "bath", "cellar", "closet", "attic"]: at(["creak_%d" % randi_range(0, 5), "creak_big", "creak_long"].pick_random(), p, -13.0, 18.0, randf_range(0.8, 1.05))
		elif space in ["barn", "stable"]: at(["barn_creak", "rope", "creak_long", "chain"].pick_random(), p, -10.0, 26.0, randf_range(0.7, 1.0))
		elif space == "woods" or space == "yard" or space == "field":
			if hush < 0.2 and day < 0.5 and randf() < 0.35: at(["owl", "shriek_far"].pick_random(), p + Vector3(randf_range(-40, 40), 6, randf_range(-40, 40)), -16.0, 120.0)
## One sound at a place. Returns the player so callers can follow or stop it.
func _go(p: Node) -> void:
	if mute: get_tree().create_timer(0.4).timeout.connect(p.queue_free)
	else: p.play(); p.finished.connect(p.queue_free)
func at(n: String, pos: Vector3, db := 0.0, reach := 22.0, pitch := 1.0, bus := "SFX") -> AudioStreamPlayer3D:
	var s := _load(n if n.begins_with("voice/") else "sfx/" + n); if s == null: return null
	var p := AudioStreamPlayer3D.new(); p.stream = s; p.volume_db = db; p.max_distance = reach * 2.2; p.unit_size = clampf(reach * 0.16, 1.5, 14.0); p.pitch_scale = pitch; p.bus = bus; p.panning_strength = 1.35; p.attenuation_filter_cutoff_hz = 6500; p.max_db = 4.0
	var w: Node = Game.world if Game.world else self
	w.add_child(p); p.global_position = pos; _go(p); return p
func loop_at(n: String, node: Node3D, db := 0.0, reach := 12.0, bus := "SFX") -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new(); p.stream = _load("loop/" + n, true); p.volume_db = db; p.max_distance = reach * 2.0; p.unit_size = clampf(reach * 0.14, 0.8, 12.0); p.bus = bus; p.panning_strength = 1.35; node.add_child(p); if not mute: p.play()
	return p
func ui(n: String, db := 0.0, pitch := 1.0, bus := "UI") -> AudioStreamPlayer:
	var s := _load("sfx/" + n); if s == null: return null
	var p := AudioStreamPlayer.new(); p.stream = s; p.volume_db = db; p.pitch_scale = pitch; p.bus = bus; add_child(p); _go(p); return p
func step(surface: String, pos: Vector3, loud: float) -> void:
	var k: int = {"leaves": 7, "grass": 6, "wood": 7, "stone": 7, "gravel": 7, "hay": 6, "corn": 7, "foam": 1, "water": 4}[surface]; if surface == "foam": at("cloth", pos, linear_to_db(loud) - 25.0, 6.0, randf_range(0.5, 0.6)); return
	at("%s_%d" % ["corn" if surface == "corn" else "step_" + surface, randi() % k], pos, linear_to_db(loud) - 1.0, 14.0, randf_range(0.9, 1.08))
## Speaks a line and waits for it. Give it a node to speak from a place in the world.
func say(id: String, from: Node3D = null, db := 0.0) -> void:
	var l: Array = Game.lines[id]; var s := _load("voice/" + id); var d := s.get_length() if s else 2.0
	if Game.test: d = 0.05
	if from:
		if is_instance_valid(voice3): voice3.queue_free()
		voice3 = AudioStreamPlayer3D.new(); voice3.stream = s; voice3.bus = "SFX"; voice3.unit_size = 4.0; voice3.max_distance = 40; voice3.volume_db = db + 4.0; from.add_child(voice3); if not mute: voice3.play()
	else: voice.stream = s; voice.volume_db = db + (3.0 if l[0] == "nell" else 1.0); if not mute: voice.play()
	talking = d; Game.subtitle.emit(Game.NAMES[l[0]], l[1], d + 0.5)
	if from and Game.world and l[0] == "walt": Game.make_noise(from.global_position, 5.0, "tape")
	await get_tree().create_timer(d + (0.0 if Game.test else 0.25), false).timeout
func shut_up() -> void:
	voice.stop(); if is_instance_valid(voice3): voice3.queue_free()
	Game.subtitle.emit("", "", 0.0)
