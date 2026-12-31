extends SceneTree
## 방 전체를 한 장씩 찍는다. godot --path game -s test/room_shot.gd -- 맵=f1+f2 폴더=…
func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	var opt := {}
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	await process_frame
	var main: Node
	for id: String in String(opt["맵"]).split("+"):
		if main:
			main.free()
		main = load("res://core/main.tscn").instantiate()
		main.first_room = id
		root.add_child(main)
		for i in 85:
			await process_frame
		main.set_process(false)
		main.set_physics_process(false)
		main.hud.visible = false
		var z: float = minf(1920.0 / main.room.width(), 1080.0 / main.room.bottom())
		main.camera.zoom = Vector2.ONE * z
		main.camera.offset = Vector2.ZERO
		main.camera.position = Vector2(main.room.width(), main.room.bottom()) / 2
		for s: Node in main.room.get_node("Spawns").get_children():
			if s.wave > 1:
				main.room.summon(s.kind, s.position)
				main.room.alive.back().modulate = Color(1, 1, 1, 0.55)
		for i in 30:
			await process_frame
		root.get_texture().get_image().save_jpg("%s/%s.jpg" % [opt["폴더"], id])
	quit()
