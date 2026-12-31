extends SceneTree
## 강화 단계에 따라 화면 한 장에 걸리는 시간을 잰다. godot --path game -s test/fps_check.gd [-- gun glove …]
func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await process_frame
	var game := root.get_node("Game")
	var main: Node = load("res://core/main.tscn").instantiate()
	main.first_room = "lab"
	root.add_child(main)
	var p: Node = main.player
	for i in 90:
		await process_frame
	for level: int in [0, 6]:
		for id: String in (OS.get_cmdline_user_args() if OS.get_cmdline_user_args() else ["sword", "spear", "hammer", "staff", "bow", "gun", "glove", "dagger"]):
			game.weapon = id
			game.level = level
			p.place(Vector2(35 * 64, 17 * 64 - 2))
			p._face(1)
			var worst := 0.0
			var n := 0
			var from := Time.get_ticks_usec()
			var last := from
			while Time.get_ticks_usec() - from < 3000000:
				p._want.attack = 0.1
				if n % 200 == 0:
					game.skill_wait = 0.0
					p._want.skill = 0.1
				await process_frame
				var now := Time.get_ticks_usec()
				if n > 5:
					worst = maxf(worst, (now - last) / 1000.0)
				last = now
				n += 1
			print("%s +%d: 평균 %.1fms, 가장 느린 장 %.1fms" % [id, level, 3000.0 / n, worst])
	quit()
