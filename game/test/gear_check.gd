extends SceneTree
## 강화 단계마다 무기 모습을 찍는다. godot --path game --fixed-fps 60 -s test/gear_check.gd -- 폴더=… 무기=sword
var dir := ""
var id := "sword"
var game: Node
var p: Node
var main: Node
func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
		if a.begins_with("무기="):
			id = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "lab"
	root.add_child(main)
	p = main.player
	main.room.get_node("Lab").boxes = false
	for i in 50:
		await physics_frame
	for level in 7:
		game.weapon = id
		game.level = level
		p.place(Vector2((28.2 if id in ["sword", "hammer", "spear", "glove", "dagger"] else 27) * 64, 17 * 64 - 2))
		p._face(1)
		main.camera.position = main._target()
		for i in 34:
			await physics_frame
		await shot("%d_0" % level)
		p._combo_left = 0.0
		p._want.attack = 0.1
		var at := {"sword": 11, "spear": 8, "hammer": 19, "staff": 10, "bow": 12, "gun": 6, "glove": 5, "dagger": 5}[id] as int
		for i in at:
			await physics_frame
		await shot("%d_1" % level)
		for i in 70:
			await physics_frame
	quit()
func shot(n: String) -> void:
	await process_frame
	var im := root.get_texture().get_image()
	var k := im.get_width() / 1600.0
	im.get_region(Rect2i(int(330 * k), int(300 * k), int(640 * k), int(400 * k))).save_png("%s/%s_%s.png" % [dir, id, n])
