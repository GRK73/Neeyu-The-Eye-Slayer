extends SceneTree
## 실전을 끝낸 화면을 찍는다. godot --path game -s test/win_shot.gd -- 폴더=…
func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	await process_frame
	var game := root.get_node("Game")
	game.keep = false
	var main: Node = load("res://core/main.tscn").instantiate()
	main.first_room = "boss3"
	root.add_child(main)
	for i in 60:
		await process_frame
	game.kills = 214
	game.gems = 131
	main.finish()
	for i in 90:
		await process_frame
	for a in OS.get_cmdline_user_args():
		root.get_texture().get_image().save_jpg(a.get_slice("=", 1) + "/win.jpg")
	quit()
