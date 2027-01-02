extends Node
## Shared state: settings, story flags, inventory, noise and saving.
signal flag_set(n: String)
signal inv_changed
signal noise(pos: Vector3, reach: float, what: String)
signal subtitle(who: String, text: String, secs: float)
signal toast(text: String)
signal objective(text: String)
const VERSION := "Build 1.7"
const FORCED := ["crank", "chime", "alarm", "ring", "tv", "tape", "bar", "wings"]   # things the story makes you do. They don't count against you
const ITEMS := {
	"flashlight": ["Flashlight", "Dad's. The switch sticks. Shake it when it dies.", "flashlight"],
	"battery": ["Batteries", "Two D cells.", "battery"],
	"housekey": ["Spare key", "Under the geraniums, where it has always been.", "key"],
	"fuse": ["Main fuse", "Sixty amps. He took it out himself.", "fuse"],
	"hat": ["Dad's hat", "Damp, and set down carefully the right way up.", "fishermans_hat"],
	"clock": ["Wind-up alarm clock", "Very loud. Set it down and walk away. You have eight seconds.", "alarm_clock_01"],
	"cellarkey": ["Cellar key", "It was hanging behind the pendulum.", "key"],
	"crystal": ["The crystal", "Cut to ring at 1420 megahertz. He took it out of the transmitter and kept it on him, so that nobody could ever answer.", "crystal"],
	"crank": ["Hand crank", "For turning the dishes. It shrieks.", "crank"],
	"tape1": ["Tape: The Wind", "Dad's handwriting. Play it again from here.", "tape"],
	"tape2": ["Tape: One Star Over", "June 1994.", "tape"],
	"tape3": ["Tape: November 8", "The label has been rubbed almost blank.", "tape"],
	"tape4": ["Tape: The Doe", "From the deer stand. He is whispering.", "tape"],
	"tape5": ["Tape: The Horn", "From the attic. He recorded his own kitchen.", "tape"],
	"tape6": ["Tape: Biscuit", "From the dog's shed. There is barking on it.", "tape"],
	"tape7": ["Tape: Nell", "It has your name on it, and no date.", "tape"],
}
const TAPES := {"tape1": ["t11", "t12", "t13"], "tape2": ["t21", "t22", "t23"], "tape3": ["t31", "t32", "t33"], "tape4": ["t61", "t62", "t63", "t64", "t65"], "tape5": ["t71", "t72", "t73"], "tape6": ["t81", "t82", "t83"], "tape7": ["t91", "t92", "t93", "t94", "t95", "t96", "t97"]}
const NAMES := {"nell": "Nell", "whis": "Nell", "walt": "Dad", "dale": "Dale", "carol": "Pharmacy", "mach": "", "ruth": "Mom", "ruthday": "", "radio": "Radio", "kid": ""}
var flags := {}
var seen: Array = []     # every fright you have already had
var inv: Array = []
var batteries := 1
var lines := {}
var sets := {"quality": 2, "sens": 1.0, "master": 1.0, "voice": 1.0, "subs": true, "fov": 74.0, "bright": 1.0, "invert": false, "bob": true, "shake": true, "lefty": false, "think": false, "fps": 0}
var touch := false
var chapter := 0
var player: Node = null
var world: Node = null
var hud: Node = null
var busy := false      # reading, inspecting or in the bag
var cine := false      # a cutscene has control
var tilts := 0         # times the needle touched red, and it was your doing
var test := false
var ruth := false       # Chapter Five: you are somebody else, ten years ago
var hard := false      # Noise Floor: no needle, no mercy, and it hears further
var ends: Array = []   # every ending you have seen
var hushed := false     # Chapter Six: nobody says anything, and neither does the screen
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	lines = JSON.parse_string(FileAccess.get_file_as_string("res://assets/lines.json"))
	touch = OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	sets.quality = 1 if OS.has_feature("mobile") else 2
	var c := ConfigFile.new()
	if c.load("user://settings.cfg") == OK:
		for k in sets: sets[k] = c.get_value("s", k, sets[k])
		ends = c.get_value("e", "ends", [])
	for a in _pairs({"fwd": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "use": [KEY_E], "light": [KEY_F], "crouch": [KEY_C, KEY_CTRL], "run": [KEY_SHIFT], "breath": [KEY_SPACE], "bag": [KEY_TAB, KEY_I], "reload": [KEY_R], "throw": [KEY_Q], "pause": [KEY_ESCAPE, KEY_P]}):
		if not InputMap.has_action(a[0]): InputMap.add_action(a[0])
		for k in a[1]:
			var e := InputEventKey.new(); e.physical_keycode = k; InputMap.action_add_event(a[0], e)
	for a in _pairs({"use": JOY_BUTTON_A, "light": JOY_BUTTON_Y, "crouch": JOY_BUTTON_B, "breath": JOY_BUTTON_LEFT_SHOULDER, "run": JOY_BUTTON_LEFT_STICK, "reload": JOY_BUTTON_RIGHT_SHOULDER, "bag": JOY_BUTTON_BACK, "throw": JOY_BUTTON_X, "pause": JOY_BUTTON_START}):
		var e := InputEventJoypadButton.new(); e.button_index = a[1]; InputMap.action_add_event(a[0], e)
	for a in _pairs({"fwd": [JOY_AXIS_LEFT_Y, -1.0], "back": [JOY_AXIS_LEFT_Y, 1.0], "left": [JOY_AXIS_LEFT_X, -1.0], "right": [JOY_AXIS_LEFT_X, 1.0]}):
		var e := InputEventJoypadMotion.new(); e.axis = a[1][0]; e.axis_value = a[1][1]; InputMap.action_add_event(a[0], e)
	for b in [[MOUSE_BUTTON_LEFT, "use"], [MOUSE_BUTTON_RIGHT, "throw"]]:
		var e := InputEventMouseButton.new(); e.button_index = b[0]; InputMap.action_add_event(b[1], e)
func save_settings() -> void:
	var c := ConfigFile.new()
	for k in sets: c.set_value("s", k, sets[k])
	c.set_value("e", "ends", ends)
	c.save("user://settings.cfg")
func ended(e: String) -> void:
	ends.erase(e); ends.append(e); if not test: save_settings()
func has(i: String) -> bool: return i in inv
func give(i: String) -> void:
	if i == "battery": batteries += 1
	elif not has(i): inv.append(i)
	toast.emit(ITEMS[i][0]); inv_changed.emit()
func take(i: String) -> void: inv.erase(i); inv_changed.emit()
func once_(n: String) -> bool:   # true the first time in this game
	if flags.has("o_" + n): return false
	flags["o_" + n] = true; return true
func flag(n: String) -> bool: return flags.get(n, false)
func set_flag(n: String) -> void:
	if flags.get(n, false): return
	flags[n] = true; flag_set.emit(n)
func until(n: String) -> void:
	while not flag(n): await flag_set
func save_game() -> void:
	var f := FileAccess.open("user://save.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"chapter": chapter, "inv": inv, "batteries": batteries, "tilts": tilts, "seen": seen, "hard": hard}))
func load_game() -> Dictionary:
	if not FileAccess.file_exists("user://save.json"): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
	return d if d is Dictionary else {}
## A sound in the world. reach is how far it carries, in metres, in still air. Wind swallows it.
func make_noise(pos: Vector3, reach: float, what := "") -> void:
	var r := reach * lerpf(1.0, 0.3, Snd.cover)
	noise.emit(pos, r, what)
	if hud: hud.needle_kick(r)
	if player and not ruth and pos.distance_to(player.global_position) < 2.5 and r > 13.0 and not what in FORCED and not cine: tilts += 1

func _pairs(d: Dictionary) -> Array: return d.keys().map(func(k): return [k, d[k]])
