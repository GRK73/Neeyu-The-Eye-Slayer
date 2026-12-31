extends "res://test/tale_check.gd"
## 훈련장: 처음 켠 흐름(두루마리 → 훈련 → 준비 장소)을 키로 끝까지 해 보고, 다시 들어가 건너뛴다.
## godot --path game --fixed-fps 60 -s test/training_check.gd -- [폴더=…] [부분=훈련|건너뛰기]
var game: Node
var p: Node
var t: Node
var bad := 0
var part := ""

func check(what: String, ok: bool, more: Variant = "") -> void:
	bad += int(not ok)
	print(what, " ", "됨" if ok else "← 틀림", " ", more)

func hold(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)

## 그 칸까지 걷는다. 막히면 그만둔다
func walk(x: float, limit := 240) -> void:
	var code := KEY_RIGHT if x * 64 > p.position.x else KEY_LEFT
	hold(code, true)
	for i in limit:
		await process_frame
		if (p.position.x - x * 64) * (1 if code == KEY_RIGHT else -1) > 0:
			break
	hold(code, false)
	await wait(8)

func reach(step: int, limit := 300) -> bool:
	for i in limit:
		if t.step >= step:
			return true
		await process_frame
	return false

func talk_through() -> void:
	while main.hud.talking():
		await key(KEY_X)
		await wait(4)

func arrive(room: String) -> bool:
	for i in 260:
		await process_frame
		if main.room.name == room and not main._moving:
			await wait(30)
			return true
	return false

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
		if a.begins_with("부분="):
			part = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	p = main.player
	await wait(20)
	if part != "건너뛰기":
		await lesson()
	if part != "훈련":
		await skip()
	print("훈련장 확인: 잘못 ", bad)
	quit(bad)

func lesson() -> void:
	main.unroll()
	await wait(130)
	await key(KEY_ESCAPE)
	check("두루마리 다음은 훈련장", await arrive("Training"), main.room.name)
	await wait(90)
	await snap()
	check("처음 말", main.hud.talking())
	await talk_through()
	t = main.room.get_node("Training")
	game.bag[0].wait = 0.0
	await wait(20)
	await snap()
	await walk(11.2)
	check("이동", await reach(1))
	hold(KEY_RIGHT, true)
	await wait(6)
	hold(KEY_C, true)
	await wait(40)
	hold(KEY_C, false)
	hold(KEY_RIGHT, false)
	await wait(20)
	check("점프", await reach(2), p.position / 64)
	await snap()
	await walk(20.6)
	hold(KEY_C, true) # 한 번 뛰어서는 못 오른다
	hold(KEY_RIGHT, true)
	await wait(50)
	hold(KEY_C, false)
	await wait(30)
	check("한 번으로는 못 오름", t.step == 2 and p.position.y > 14 * 64, p.position / 64)
	hold(KEY_RIGHT, false)
	await walk(20.4)
	hold(KEY_C, true)
	await wait(22)
	hold(KEY_C, false)
	await wait(2)
	hold(KEY_C, true)
	hold(KEY_RIGHT, true)
	await wait(40)
	hold(KEY_C, false)
	hold(KEY_RIGHT, false)
	await wait(20)
	check("2단 점프", await reach(3), p.position / 64)
	await walk(31)
	await snap()
	hold(KEY_DOWN, true)
	await wait(2)
	await key(KEY_C)
	hold(KEY_DOWN, false)
	check("내려가기", await reach(4), p.position / 64)
	await walk(36)
	await key(KEY_Z)
	await wait(70)
	check("돌진 한 번", t.count == 1, t.count)
	await key(KEY_Z)
	check("돌진", await reach(5))
	await walk(38)
	await walk(34)
	for i in 3: # 처음은 일부러 맞고, 다음부터 돌진으로 뚫는다
		for j in 300:
			await process_frame
			if is_instance_valid(t._shot):
				break
		await wait(45)
		if i < 2:
			await snap()
		await wait(33)
		if i > 0:
			hold(KEY_RIGHT if i == 1 else KEY_LEFT, true)
			await key(KEY_Z)
			hold(KEY_RIGHT if i == 1 else KEY_LEFT, false)
		await wait(24)
		if i == 0:
			await wait(10)
			check("맞으면 다시", t.count == 0 and t._note != "" and game.hp == game.max_hp, [t.count, t._note, game.hp])
			await snap()
	check("붉은 자리", await reach(6), [t.count, t._note])
	await wait(80)
	await snap()
	await walk(55.4)
	for i in 12:
		await key(KEY_X)
		await wait(12)
	check("공격", await reach(7), t.count)
	await key(KEY_V)
	await wait(25)
	await snap()
	check("스킬", await reach(8))
	await wait(50)
	await walk(67.4)
	await wait(10)
	await snap()
	await key(KEY_UP)
	check("새 무기", await reach(9), game.bag)
	await walk(70.2)
	await wait(20)
	await key(KEY_Q)
	check("무기 교체", await reach(10))
	await wait(60)
	for i in 14:
		if main.player.linked():
			break
		await key(KEY_X)
		await wait(14)
	check("연계 준비", main.player.linked(), game.weapon)
	await key(KEY_Q)
	await wait(12)
	await snap()
	check("연계", await reach(11), [t.count, game.weapon])
	await wait(60)
	await walk(78.4)
	await wait(10)
	await snap()
	check("물약 받음", game.potions == 1 and game.hp <= 50.0, [game.potions, game.hp])
	await key(KEY_E)
	check("물약", await reach(12), game.hp)
	await walk(81)
	await wait(60)
	await snap()
	for i in 200: # 가장 가까운 눈까리에게 다가가 벤다
		if t.step > 12:
			break
		var foes: Array = main.room.alive
		if foes:
			var m: Node = foes[0]
			for one: Node in foes:
				if absf(one.position.x - p.position.x) < absf(m.position.x - p.position.x):
					m = one
			if absf(m.position.x - p.position.x) > 90:
				await walk(m.position.x / 64 - signf(m.position.x - p.position.x), 25)
			if not is_instance_valid(m):
				continue
			hold(KEY_RIGHT if m.position.x > p.position.x else KEY_LEFT, true)
			await wait(2)
			hold(KEY_RIGHT if m.position.x > p.position.x else KEY_LEFT, false)
			hold(KEY_LEFT, false)
			hold(KEY_RIGHT, false)
			await key(KEY_V if i % 6 == 0 else KEY_X)
		await wait(10)
	check("실전 연습", await reach(13), [t.count, main.room.alive.size()])
	check("재화 없음", game.coins == 0 and game.saved.eyes == 0, [game.coins, game.saved.eyes])
	await wait(20)
	await walk(95.3)
	await wait(20)
	await snap()
	check("마침 기록", game.saved.trained)
	await key(KEY_UP)
	check("준비 장소로", await arrive("Camp"), main.room.name)
	check("처음 이야기", main.hud.talking())
	await wait(40)
	await snap()
	await talk_through()
	check("처음 무기로", game.bag.size() == 1 and game.weapon == "sword" and game.potions == 0, game.bag)

func skip() -> void:
	game.saved.trained = true
	game.saved.told = true
	var kinds: Array = main.room.get_node("Doors").get_children().map(func(d: Node) -> String: return d.kind)
	check("문 넷", kinds == ["start", "lab", "hard", "training"], kinds)
	await wait(60)
	var way: Node = main.room.get_node("Doors").get_child(3)
	p.place(way.position)
	await wait(20)
	await snap()
	await key(KEY_UP)
	check("다시 들어감", await arrive("Training"), main.room.name)
	check("다시 올 때는 말 없음", not main.hud.talking())
	await key(KEY_ESCAPE)
	await wait(10)
	await snap()
	for i in 10:
		await key(KEY_DOWN)
	await key(KEY_RIGHT)
	await key(KEY_RIGHT)
	await wait(5)
	await snap()
	await key(KEY_ENTER)
	check("건너뛰기", await arrive("Camp"), main.room.name)
	check("멈춤 풀림", not paused and p.control)
