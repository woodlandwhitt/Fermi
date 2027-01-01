extends Node
## Plays the opening in even steps and photographs it.  film.tscn -- step every [part]   ->  /tmp/shots/film_N.png
func _ready() -> void:
	var A := OS.get_cmdline_user_args(); Game.test = false; if A.size() < 4: Game.set_meta("fast", true)
	else: Game.set_meta("nowarm", true)
	AudioServer.set_bus_mute(0, true); Game.sets.quality = 1
	var m = load("res://main.tscn").instantiate(); m.again = "menu"; add_child(m); while m.S == null or m.load_l.visible: await get_tree().process_frame
	while m.menu == null: await get_tree().process_frame
	await m._leave_menu(); DirAccess.make_dir_recursive_absolute("/tmp/shots"); var f := Film.new(m); f.step = float(A[0]); m.add_child(f); var every := int(A[1]); var parts := A[2].split(",") if A.size() > 2 else PackedStringArray(["all"]); var st := {"on": true, "part": ""}
	var go := func():
		if parts[0] == "all": await f.play()
		else:
			Game.chapter = 0; Game.cine = true; f.letterbox(); for p in parts: st.part = p; m.hud.black.color.a = 0.0; await f.call("_" + p)
		st.on = false
	if OS.has_environment("CLEAN"): m.hud.card.visible = false; m.hud.card2.visible = false
	go.call(); var n := 0; var k := 0; var was := "-"; var warm := 0
	while st.on:
		RenderingServer.render_loop_enabled = (n + 1) % every == 0   # only draws the frames it is going to keep
		await get_tree().process_frame; n += 1
		if n % every != 0: continue
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/shots/film_%03d.png" % k); print("FILM ", k, " ", st.part, " frame ", n); k += 1
		# cloth, leaves and skin are drawn without the sun until their own shader is compiled, which takes this machine a while: wait for it
		if m.hud.card.text == "FERMI" and m.hud.card2.modulate.a > 0.6: break
		if st.part != was: was = st.part; warm = 0
		OS.delay_msec([26000, 14000, 8000, 0][mini(warm, 3)]); warm += 1
	get_tree().quit()
