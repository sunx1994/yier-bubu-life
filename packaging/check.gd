extends SceneTree

# Runs from outside the exported PCK, never shipped with the game.
func _initialize() -> void:
	var manifest := OS.get_cmdline_user_args()[0]
	var entries := FileAccess.get_file_as_string(manifest).split("\n", false)
	if entries.size() < 4 or not OS.get_user_data_dir().ends_with("/BearDay"):
		quit(1)
		return
	for path in entries:
		var resource := ResourceLoader.load(path)
		if not resource or (resource is PackedScene and not resource.can_instantiate()):
			printerr("Missing or invalid: ", path)
			quit(1)
			return
	print("CHECKED ", entries.size())
	quit()
