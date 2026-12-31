extends Control
## The recorder's needle. It shows how much noise you are making. Near the Hush it falls below zero.
var level := 0.0
var shown := 0.0
var vel := 0.0
var alpha := 0.0
func _process(dt: float) -> void:
	level = move_toward(level, 0.0, dt * (0.55 + level * 0.9)); var goal := level * (1.0 - Snd.hush) - Snd.hush * (0.30 + 0.03 * sin(Time.get_ticks_msec() * 0.03))
	vel += ((goal - shown) * 130.0 - vel * 13.0) * dt; shown = clampf(shown + vel * dt, -0.32, 1.12); queue_redraw()
func _draw() -> void:
	var s := size; var c := Vector2(s.x / 2, s.y * 1.06); var r := s.y * 0.86; var f: Font = load("res://assets/fonts/uib.ttf"); var warm := Color(1.0, 0.86, 0.6)
	draw_style_box(_box(Color(0.035, 0.032, 0.03, 0.80), 8), Rect2(Vector2.ZERO, s)); draw_style_box(_box(Color(0.80, 0.72, 0.54, 0.16 + 0.05 * (1.0 - Snd.hush)), 5), Rect2(Vector2(6, 6), s - Vector2(12, 12)))
	for i in 23:
		var t := i / 22.0; var a := lerpf(-0.80, 0.80, t); var d := Vector2(sin(a), -cos(a)); var red := t > 0.78; var low := t < 0.19; var k := Color(0.95, 0.24, 0.16) if red else (Color(0.45, 0.6, 0.85, 0.75) if low else warm); draw_line(c + d * r, c + d * (r - (9 if i % 4 == 0 else 5)), k, 1.6 if i % 4 == 0 else 1.0, true)
	for q in [[0.19, "0"], [0.46, "10"], [0.78, "20"]]: var a := lerpf(-0.80, 0.80, q[0]); draw_string(f, c + Vector2(sin(a), -cos(a)) * (r - 21) + Vector2(-8, 4), q[1], HORIZONTAL_ALIGNMENT_CENTER, 16, 11, Color(warm, 0.8))
	var a := lerpf(-0.80, 0.80, 0.19 + shown * 0.81 if shown > 0 else 0.19 + shown * 0.6); var tip := c + Vector2(sin(a), -cos(a)) * (r - 3); var root := c + Vector2(sin(a), -cos(a)) * (r * 0.33); draw_line(root + Vector2(1.5, 2), tip + Vector2(1.5, 2), Color(0, 0, 0, 0.5), 2.0, true); draw_line(root, tip, Color(0.98, 0.93, 0.85), 1.7, true)
	draw_string(f, Vector2(12, s.y - 11), "NOISE", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(warm, 0.55))
	var w := s.x * 0.34; var x := s.x - w - 12; draw_rect(Rect2(x, s.y - 17, w, 4), Color(1, 1, 1, 0.12)); draw_rect(Rect2(x, s.y - 17, w * Snd.cover, 4), Color(0.72, 0.84, 0.92, 0.75)); draw_string(f, Vector2(x, s.y - 20), "WIND", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(warm, 0.55))
static func _box(c: Color, r: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new(); b.bg_color = c; b.set_corner_radius_all(r); return b
