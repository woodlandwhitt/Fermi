extends Node
## Plays a little of everything, goes back to the title the way a player would, and starts again, over and over.
## Worth running in a release build too: a script left waiting outside the tree only hangs there.
static var n := 0
static var first := 0
const DO := ["1", "2 menu", "3", "4 menu", "roam", "film", "2 retry", "end", "5", "ruth menu", "6", "deep menu", "1 menu"]
var free_roam := false
var m: Node
func to_title() -> void: m.to_title()
func retry() -> void: m.retry()
var menu: Control: get = _menu
func _menu() -> Control: return m.menu if is_instance_valid(m) else null
func open_() -> bool: return is_instance_valid(Game.hud.pausep) and not Game.hud.pausep.is_queued_for_deletion()
func expect(n: String, v: bool) -> void: print("OK   " if v else "FAIL ", n)
func phone() -> void:   # the back gesture, and leaving the app
	var H: Node = Game.hud; var f := func(): for i in 4: await get_tree().process_frame
	H.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await f.call(); expect("back opens the pause screen", open_() and get_tree().paused)
	for b in H.pausep.find_children("*", "Button", true, false): if b.text == "Settings": b.pressed.emit(); break
	await f.call(); H.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await f.call(); expect("back leaves the settings, not the pause screen", open_() and H.pausep.find_children("*", "Button", true, false).any(func(b): return b.text == "Resume"))
	H.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await f.call(); expect("back again and you are playing", not open_() and not get_tree().paused)
	H.bag(); await f.call(); H.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await f.call(); expect("back closes the bag", not Game.busy and not open_())
	H.notification(NOTIFICATION_APPLICATION_PAUSED); await f.call(); expect("leaving the app pauses", open_() and get_tree().paused); H.close_all(); await f.call()
func deep() -> void:   # as far as the big room under the ground, and then leave her there in the dark
	await secs(3.0); var sk = m.S.get_node("Sink"); while sk.low == null or m.P.freeze: await secs(0.1)
	m.P.put(Cave.O + Vector3(0, -2.3, -13.2), 0.0); while sk.stage < 1 or m.P.freeze: await secs(0.1)
	m.P.put(sk.C.at(-0.3, -4.4, -32.0), 0.0); while sk.stage < 2: await secs(0.1)
	m.P.put(sk.C.at(-0.4, -5.1, -38.0), 0.0); await secs(3.0); m.retry(); await secs(3.0); expect("trying again leaves her at the top of the big room", absf(m.P.global_position.z - Cave.O.z + 31.8) < 1.5 and sk.D.on and Game.hushed)
func ruth() -> void:   # as far as the kitchen, and then leave her there
	await secs(6.0); var nov = m.S.get_node("November"); var t := 0; m.P.put(m.W.homestead.c(-0.28, 0.05, 4.2), 0.0)
	while not Game.ruth and t < 3000:
		if is_instance_valid(nov.job_b): nov.job_b.get_meta("act").call()
		if nov.Q.holds(m.P.global_position) and not m.P.freeze and nov.Q.to_local(m.P.global_position).z > -6.0: m.P.put(nov.Q.at(0, 0.03, -7.2), 0.0); for i in 3: Game.set_flag("farm_%d" % i)
		t += 1; await secs(0.1)
	expect("she is Ruth, and the bag is hers", Game.ruth and Game.inv.is_empty()); await secs(3.0); m.retry(); await secs(3.0); expect("trying again leaves her in the kitchen", Game.ruth and m.W.inside(m.P.global_position + Vector3.UP))
func secs(s: float) -> void: for i in int(s * 60.0): await get_tree().physics_frame
func _ready() -> void:
	Game.test = true; Snd.mute = true; Game.set_meta("fast", true); m = load("res://main.tscn").instantiate(); add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	m.to_menu(); await secs(1.0); var what: PackedStringArray = DO[n].split(" "); var want := int(what[0])
	match what[0]:
		"roam": m.roam_entities = true; m.walk("night"); free_roam = true; await secs(12.0); want = Game.chapter
		"film": m.start(0); await secs(9.0); want = Game.chapter
		"end": m.start(4, {"inv": ["flashlight"]}); await secs(6.0); want = Game.chapter
		"ruth": m.start(5); await ruth(); want = 5
		"deep": m.start(6); await deep(); want = 6
		_: var d = JSON.parse_string('{"chapter": %s, "inv": ["flashlight"], "batteries": 2, "tilts": 1}' % what[0]); m.start(want, d); await secs(8.0)   # a save from Build 1.2 looks like this
	if "retry" in what: m.retry(); await secs(4.0)
	if what[0] == "4": await phone()
	var p: Vector3 = m.P.global_position; var mem := OS.get_static_memory_usage() / 1048576; if n == 0: first = mem
	print("OK   %-8s chapter %d at %s in the %s, bag %d, memory %d MB, objects %d" % [DO[n], Game.chapter, p.snapped(Vector3.ONE * 0.1), m.W.space_at(p + Vector3.UP), Game.inv.size(), mem, Performance.get_monitor(Performance.OBJECT_COUNT)])
	if Game.chapter != 6 and (Game.hushed or Snd.own_heart or m.P.deck): print("FAIL still under the ground")
	if what[0] != "ruth" and (Game.ruth or Snd.gone.wind + Snd.gone.day + Snd.gone.all > 0.0): print("FAIL still Ruth's afternoon")
	if Game.chapter != want: print("FAIL wrong chapter")
	n += 1
	if n >= DO.size(): print("AGAIN OK" if mem < first * 1.3 + 40 else "AGAIN FAIL memory grows from %d to %d MB" % [first, mem]); get_tree().quit(); return
	if what[0] == "end": Game.test = false; m.finish()
	elif "menu" in what:   # the real button, from the real pause screen
		Game.hud.pause(); for i in 5: await get_tree().process_frame
		for b in Game.hud.find_children("*", "Button", true, false): if b.text == "Quit to title": b.pressed.emit(); return
		print("FAIL no button")
	else: m.to_title()
