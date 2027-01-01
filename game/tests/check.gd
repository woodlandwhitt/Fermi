extends Node
func _ready() -> void:
	for d in ["res://scripts/", "res://tests/"]:
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd") and f != "check.gd": var s = load(d + f); print("OK " if s and s.can_instantiate() else "BAD ", f)
	get_tree().quit()
