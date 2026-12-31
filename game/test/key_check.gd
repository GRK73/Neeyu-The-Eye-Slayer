extends "res://test/tale_check.gd"
## 키 설정: 바꾸기, 서로 바꾸기, 되돌리기, 바꾼 키로 움직이기, 안내 글. godot --path game --fixed-fps 60 -s test/key_check.gd -- 폴더=…
var game: Node
var bad := 0

func check(what: String, ok: bool, more: Variant = "") -> void:
	bad += int(not ok)
	print(what, " ", "됨" if ok else "틀림 " + str(more))

func menu() -> Node:
	for c in main.get_children():
		if c is CanvasLayer and c.get_child_count() and "waiting" in c.get_child(0):
			return c.get_child(0)
	return null

func tap(code: Key) -> void:
	await key(code)
	await wait(3)

func change(row: int, code: Key) -> void:
	menu().at = row
	await tap(KEY_ENTER)
	await tap(code)

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	game.saved.told = true
	game.saved.tale = true
	game.saved.trained = true
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	await wait(60)
	var p: Node = main.player
	await tap(KEY_ESCAPE)
	check("Esc로 열림", menu() != null and paused)
	await wait(5)
	await snap()
	var x: float = p.position.x
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	check("아래로 고르기", menu().at == 2, menu().at)
	await tap(KEY_UP)
	await tap(KEY_UP)
	await tap(KEY_UP)
	check("위로 돌아 닫기", menu().at == 11, menu().at)
	await tap(KEY_LEFT)
	check("왼쪽 단추", menu().at == 10, menu().at)
	menu().at = 4
	await tap(KEY_ENTER)
	check("기다림", menu().waiting)
	await wait(5)
	await snap()
	await tap(KEY_ESCAPE)
	check("취소", menu() != null and not menu().waiting and game.key_of("attack") == KEY_X)
	await change(4, KEY_A)
	check("공격 A", game.key_of("attack") == KEY_A and KEY_A not in game.spare_keys("left"), game.spare_keys("left"))
	await change(2, KEY_V)
	check("점프와 스킬 서로 바꿈", game.key_of("jump") == KEY_V and game.key_of("skill") == KEY_C)
	await snap()
	await change(9, KEY_G)
	await change(6, KEY_SPACE)
	check("돌진 스페이스", game.key_of("dash") == KEY_SPACE and KEY_SPACE not in game.spare_keys("jump"))
	await change(7, KEY_META)
	check("못 쓰는 키는 거절", menu().waiting and game.key_of("swap") == KEY_Q)
	await tap(KEY_TAB)
	check("함께 쓰던 키를 대표로", game.key_of("swap") == KEY_TAB and not menu().waiting)
	check("뒤에서 움직이지 않음", is_equal_approx(p.position.x, x) and p.state == 0)
	await tap(KEY_ESCAPE)
	check("닫힘", menu() == null and not paused)
	await wait(20)
	await snap()
	var used := {}
	for a: String in game.KEYS:
		for e in InputMap.action_get_events(a):
			if e is InputEventKey:
				check_once(used, e.physical_keycode, a)
	await key(KEY_A)
	await wait(4)
	check("A로 공격", p.state == 1, p.state)
	await wait(60)
	await key(KEY_X)
	await wait(4)
	check("X는 이제 공격 아님", p.state == 0, p.state)
	await key(KEY_V)
	await wait(4)
	check("V로 점프", not p.is_on_floor())
	await wait(70)
	await key(KEY_SPACE)
	await wait(3)
	check("스페이스로 돌진", p.state == 2, p.state)
	await wait(60)
	p.place(main.room.get_node("Tale").position)
	await wait(10)
	await snap()
	await key(KEY_UP)
	await wait(4)
	check("위 키는 이제 고르기 아님", main.tale == null)
	await key(KEY_G)
	await wait(4)
	check("G로 고르기", main.tale != null)
	await wait(130)
	await tap(KEY_A)
	await wait(20)
	await snap()
	await tap(KEY_ESCAPE)
	await wait(140)
	check("두루마리 Esc는 닫기만", main.tale == null and menu() == null)
	var kept: Variant = JSON.parse_string(JSON.stringify(game.saved))
	game.reset_keys()
	check("되돌림", game.key_of("attack") == KEY_X and game.key_of("interact") == KEY_UP)
	game.saved.merge(kept, true)
	game.bind_keys()
	check("저장했다 읽어도 같음", game.key_of("attack") == KEY_A and game.key_of("interact") == KEY_G and game.key_text("dash") == "스페이스")
	await tap(KEY_ESCAPE)
	menu().at = 10
	await tap(KEY_ENTER)
	check("단추로 되돌림", game.saved.keys.is_empty() and game.key_of("jump") == KEY_C)
	menu().at = 11
	await tap(KEY_ENTER)
	check("단추로 닫힘", menu() == null and not paused)
	print("키 설정 확인: 잘못 ", bad)
	quit()

func check_once(used: Dictionary, code: int, a: String) -> void:
	if used.has(code):
		check("겹친 키 " + a + " " + used[code], false, OS.get_keycode_string(code))
	used[code] = a
