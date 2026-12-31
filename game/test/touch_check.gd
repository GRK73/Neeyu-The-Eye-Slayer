extends "res://test/training_check.gd"
## 휴대폰 조작을 손가락 신호로 해 본다. godot --path game --resolution 1170x540 --fixed-fps 60 -s test/touch_check.gd -- [폴더=…] [웹글꼴]
var pad: Node

func finger(id: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = root.get_final_transform() * at
	e.pressed = down
	Input.parse_input_event(e)

func slide(id: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = root.get_final_transform() * at
	Input.parse_input_event(e)

func tap(at: Vector2, frames := 3, id := 1) -> void:
	finger(id, at, true)
	await wait(frames)
	finger(id, at, false)
	await wait(3)

func button(action: String, frames := 3, id := 1) -> void:
	await tap(pad._spot(action), frames, id)

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	game.touch = true
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	p = main.player
	for c in main.get_children():
		if c is CanvasLayer and c.get_child_count() and "_fingers" in c.get_child(0):
			pad = c.get_child(0)
	await wait(20)
	var mid: Vector2 = pad.size / 2
	print("화면 ", pad.size)
	main.unroll()
	await wait(200)
	await tap(mid)
	await wait(5)
	await tap(mid)
	await wait(110)
	check("두드려 넘기기", main.tale and main.tale.page >= 1, main.tale.page if main.tale else -1)
	await snap()
	await tap(pad.skip_rect(pad.size).get_center())
	check("건너뛰기 단추", await arrive("Training"), main.room.name)
	for i in 120:
		if main.hud.talking():
			break
		await wait(1)
	check("말", main.hud.talking())
	for i in 12:
		if main.hud.talking():
			await tap(mid)
			await wait(4)
	check("말 넘기기", not main.hud.talking())
	t = main.room.get_node("Training")
	await wait(20)
	await snap()
	finger(0, Vector2(260, 800), true) # 막대
	await wait(2)
	slide(0, Vector2(360, 800))
	await wait(50)
	check("오른쪽으로 걷기", p.position.x > 7 * 64 and p.velocity.x > 200, p.position.x / 64)
	await wait(35)
	await snap()
	check("이동 단계", await reach(1))
	finger(1, pad._spot("jump"), true) # 걸으면서 점프
	await wait(30)
	check("걸으며 점프", p.position.y < 16 * 64 and p.velocity.x > 200, p.position / 64)
	finger(1, pad._spot("jump"), false)
	await wait(40)
	finger(0, Vector2(360, 800), false)
	await wait(12)
	check("손 떼면 섬", absf(p.velocity.x) < 1 and not Input.is_action_pressed("right"))
	check("점프 단계", await reach(2), p.position / 64)
	p.place(Vector2(31, 11) * 64)
	await wait(20)
	t.step = 3
	finger(0, Vector2(260, 800), true)
	await wait(2)
	slide(0, Vector2(262, 890))
	await wait(3)
	await button("jump")
	finger(0, Vector2(262, 890), false)
	check("발판 내려가기", await reach(4), p.position / 64)
	await wait(20)
	await button("dash")
	check("돌진", t.count == 1 or t.step > 4, t.count)
	t.step = 6
	t.count = 0
	t._rest = 0.0
	p.place(Vector2(55.4, 17) * 64)
	await wait(10)
	for i in 8:
		await button("attack")
		await wait(12)
	check("3타", await reach(7), t.count)
	await wait(20)
	await button("skill")
	await wait(20)
	await snap()
	check("스킬", await reach(8))
	p.place(Vector2(67.5, 17) * 64)
	await wait(20)
	await snap()
	check("확인 단추가 뜬다", pad._shown("interact"))
	await button("interact")
	check("망치 받기", game.bag.size() == 2, game.bag)
	await wait(60)
	await button("swap")
	check("교체", await reach(10))
	await tap(pad._pause_at())
	await wait(10)
	check("멈춤", paused)
	await snap()
	var menu: Node
	for c in main.get_children():
		if c is CanvasLayer and c.get_child_count() and "_items" in c.get_child(0):
			menu = c.get_child(0)
	await tap(menu._rect(0).get_center())
	await wait(5)
	check("계속하기", not paused and not Input.is_action_pressed("pause"))
	await tap(pad._pause_at())
	await wait(10)
	for c in main.get_children():
		if c is CanvasLayer and c.get_child_count() and "_items" in c.get_child(0):
			menu = c.get_child(0)
	await tap(menu._rect(1).get_center())
	check("훈련 건너뛰기", await arrive("Camp"), main.room.name)
	for i in 20:
		if main.hud.talking():
			await tap(mid)
			await wait(4)
	p.place(main.room.get_node("Doors").get_child(0).position)
	await wait(100)
	await snap()
	await button("interact")
	check("출격", await arrive("F1"), main.room.name)
	game.bag.append({id = "gun", level = 3, wait = 0.0})
	game.potions = 2
	await wait(90)
	await snap()
	await key(KEY_LEFT)
	await wait(5)
	check("키보드를 누르면 단추가 사라진다", not game.touch)
	await snap()
	await tap(mid)
	check("만지면 다시", game.touch)
	main._enter("lab", "")
	await wait(200)
	await snap()
	print("휴대폰 조작 확인: 잘못 ", bad)
	quit(bad)
