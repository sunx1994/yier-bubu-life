extends SceneTree

func _initialize() -> void:
	var out := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	out.store_line("Godot Engine\n" + Engine.get_license_text())
	for component in Engine.get_copyright_info():
		out.store_line("\n" + component.name)
		for part in component.parts:
			for author in part.copyright:
				out.store_line(author)
			out.store_line(part.license)
	var licenses := Engine.get_license_info()
	for key in licenses:
		out.store_line("\n" + key + "\n" + licenses[key])
	out.close()
	quit()
