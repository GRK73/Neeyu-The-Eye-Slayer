extends SceneTree
## 니유의 여러 동작을 한 장에 늘어놓아 미리보기와 비교한다. godot --path game -s test/pose_sheet.gd -- 결과.png

const POSES := [["idle", 0.0], ["run", 0.1], ["dash", 0.15], ["jump", 0.14], ["attack1", 0.05], ["attack1", 0.125], ["attack2", 0.125], ["attack3", 0.25], ["attack3", 0.41], ["air_attack", 0.13], ["hurt", 0.06], ["down", 1.0]]


func _initialize() -> void:
	await process_frame
	root.size = Vector2i(1800, 1000)
	root.content_scale_size = Vector2i(1800, 1000)
	RenderingServer.set_default_clear_color(Color("cfd6e6"))
	for i in POSES.size():
		var rig: UnitRig = load("res://units/neeyu/neeyu.tscn").instantiate()
		root.add_child(rig)
		rig.position = Vector2(170 + 300 * (i % 6), 430 + 500 * (i / 6))
		rig.scale = Vector2.ONE * 0.3
		rig.play(POSES[i][0], 0.0)
		rig.player.seek(POSES[i][1], true)
		rig.player.speed_scale = 0.0
	for i in 40:
		await process_frame
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()
