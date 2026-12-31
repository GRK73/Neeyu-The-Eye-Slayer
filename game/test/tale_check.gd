extends SceneTree
## 두루마리 이야기를 넘기며 찍는다. godot --path game --fixed-fps 60 -s test/tale_check.gd -- 폴더=…
var dir := ""
var n := 0
var main: Node

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
	await process_frame
	root.get_node("Game").saved.trained = true # 훈련장으로 가지 않고 준비 장소에 머문다. 훈련은 training_check.gd
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	await wait(20)
	main.unroll()
	for t: int in [40, 25, 50, 45, 45]:
		await wait(t)
		await snap()
	await wait(220)
	await snap()
	var tale: Node = main.tale
	for i in 6:
		await key(KEY_X)
		await wait(38)
		if i == 0:
			await snap()
		await wait(95)
		if i == 1:
			await snap()
		await key(KEY_X) # 그리는 중에 누르면 바로 완성
		await wait(130 if i == 5 else 20)
		await snap()
		if tale.page != i + 1:
			print("넘기기 틀림 ", i, " ", tale.page)
	await key(KEY_X)
	await wait(35)
	await snap()
	await wait(130)
	await snap()
	print("닫힌 뒤: 두루마리 없음 %s, 화면 정보 %s, 본 것으로 %s, 대화 %s" % [main.tale == null, main.hud.visible, root.get_node("Game").saved.tale, main.hud.talking()])
	while main.hud.talking():
		await key(KEY_X)
		await wait(4)
	print("조작 돌아옴 ", main.player.control)
	main.player.place(main.room.get_node("Tale").position)
	await wait(20)
	await snap()
	await key(KEY_UP)
	await wait(120)
	print("다시 펼침 ", main.tale != null)
	await key(KEY_ESCAPE)
	await wait(130)
	print("Esc로 닫힘 ", main.tale == null, " 조작 ", main.player.control, " 대화 ", main.hud.talking())
	quit()

func wait(k: int) -> void:
	for i in k:
		await process_frame

func key(code: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await wait(2)

func snap() -> void:
	if dir:
		root.get_texture().get_image().save_jpg("%s/%02d.jpg" % [dir, n], 0.92)
		n += 1
