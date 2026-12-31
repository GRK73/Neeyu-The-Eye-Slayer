extends SceneTree
## 창 스킬의 길 폭발을 차례로 찍는다. godot --path game --fixed-fps 60 -s test/blast_check.gd -- 폴더=… 강화=3
var dir := ""
var level := 3
func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
		if a.begins_with("강화="):
			level = int(a.get_slice("=", 1))
	await process_frame
	var game := root.get_node("Game")
	var main: Node = load("res://core/main.tscn").instantiate()
	main.first_room = "shop3"
	root.add_child(main)
	var p: Node = main.player
	for i in 40:
		await physics_frame
	game.weapon = "spear"
	game.level = level
	p.place(Vector2(700, 16 * 64.0))
	p._face(1)
	for gap: float in [170.0, 330.0, 480.0]:
		main.room.summon("basic", Vector2(700 + gap, 16 * 64.0))
		main.room.alive.back().hp = 100000.0
	for i in 26:
		await physics_frame
		p.invincible = 0.2
	game.skill_wait = 0.0
	p._want.skill = 0.1
	for i in 60:
		await physics_frame
		p.invincible = 0.2
		if i % 4 == 0:
			await process_frame
			root.get_texture().get_image().save_jpg("%s/b%d_%02d.jpg" % [dir, level, i])
	quit()
