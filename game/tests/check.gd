extends Node
func _ready() -> void:
	for f in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd"): var s = load("res://scripts/" + f); print("OK " if s and s.can_instantiate() else "BAD ", f)
	get_tree().quit()
