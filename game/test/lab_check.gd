extends SceneTree
## 무기 시험장의 기능을 하나씩 눌러 보고, 폴더=…를 주면 화면도 남긴다. godot --path game --fixed-fps 60 -s test/lab_check.gd -- 폴더=… 부분=1
var game: Node
var main: Node
var p: Node
var lab: Node
var dir := ""
var bad := 0
var n := 0
var part := 0 ## 부분=1 앞쪽만, 부분=2 뒤쪽만

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
		if a.begins_with("부분="):
			part = int(a.get_slice("=", 1))
	await process_frame
	game = root.get_node("Game")
	game.saved.told = true # 처음 이야기는 건너뛴다
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "camp"
	root.add_child(main)
	p = main.player
	await run()
	print("시험장 확인: 잘못 ", bad)
	quit(bad)

func wait(frames: int) -> void:
	for i in frames:
		await physics_frame

func check(what: String, ok: bool, more := "") -> void:
	bad += int(not ok)
	print(what, " ", "됨" if ok else "← 잘못", " ", more)

func key(code: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await wait(2)

func up() -> void:
	Input.action_press("interact")
	await wait(3)
	Input.action_release("interact")
	await wait(3)

func snap() -> void:
	if dir:
		await process_frame
		var im := root.get_texture().get_image()
		im.resize(1200, 675)
		im.save_jpg("%s/%03d.jpg" % [dir, n], 0.88)
		n += 1

func stand(x: float, y := 17.0) -> void:
	p.place(Vector2(x * 64, y * 64 - 2))
	p._face(1)
	p.dash_wait = 0.0
	game.skill_wait = 0.0
	main.camera.position = main._target()
	await wait(20)

func run() -> void:
	await wait(60)
	if part != 2:
		await weapons()
	if part != 1:
		if part == 2:
			main.go("lab", "")
			await wait(90)
			lab = main.room.get_node("Lab")
		await switches()

## 문, 진열대, 무기마다 때리기
func weapons() -> void:
	var doors: Array = main.room.get_node("Doors").get_children()
	check("숲 입구 문", doors.size() == 4 and not doors[2].opened and doors[0].target == "f1" and doors[1].target == "lab")
	p.place(doors[0].position)
	main.camera.position = main._target()
	await wait(30)
	await snap()
	p.place(doors[1].position)
	await wait(20)
	await up()
	await wait(70)
	check("문으로 시험장에 들어가기", main.room.lab)
	lab = main.room.get_node("Lab")
	for id: String in ["spear", "hammer", "staff", "bow", "gun", "glove", "dagger", "sword"]:
		var gift: Node = main.room.get_node("Gift_" + id)
		await stand(gift.position.x / 64)
		await up()
		check("진열대 " + id, game.weapon == id and gift.weapon == id)
	for q: Array in [["sword", 28.6, 17.0, "skill"], ["hammer", 37.2, 17.0, "attack"], ["hammer", 46.8, 17.0, "dash"], ["spear", 46.6, 17.0, "attack"], ["staff", 36.0, 17.0, "skill"], ["bow", 35.0, 17.0, "attack"], ["spear", 36.0, 17.0, "skill"], ["bow", 53.4, 13.0, "skill"], ["gun", 28.0, 17.0, "attack"], ["glove", 28.6, 17.0, "attack"], ["dagger", 36.6, 17.0, "skill"]]:
		game.weapon = q[0]
		await wait(100)
		await stand(q[1], q[2])
		p._want[q[3]] = 0.1
		for i in 60:
			await physics_frame
			if lab.hits > 0 and lab._clock - lab._last_at < 0.03:
				break
		await wait(2)
		await snap()
		await wait(50)
		check("%s %s로 때리기" % [q[0], q[3]], lab.hits > 0 and lab._clock - lab._last_at < 1.5, "%d번 합계 %.0f 초당 %.0f" % [lab.hits, lab.total, lab.per_second()])

## 숫자 키와 되살아나는 적
func switches() -> void:
	var bat: Node = main.room.get_node("Dummy_bat_57")
	var home: Vector2 = bat.position
	bat.hit(5, Vector2(400, -200), true)
	await wait(12)
	var far: float = bat.position.distance_to(home)
	await wait(150)
	check("공중 연습용이 제자리로", bat.position.distance_to(home) < 16, "밀려난 거리 %.0f, 남은 거리 %.0f" % [far, bat.position.distance_to(home)])
	await key(KEY_2)
	await wait(5)
	check("느리게 보기", is_equal_approx(Engine.time_scale, 0.5), str(Engine.time_scale))
	await key(KEY_2)
	await key(KEY_2)
	await wait(5)
	check("원래 속도", is_equal_approx(Engine.time_scale, 1.0))
	await key(KEY_3)
	game.skill_wait = 5.0
	p.dash_wait = 1.0
	await wait(3)
	check("대기 없음", game.skill_wait == 0.0 and p.dash_wait == 0.0)
	await key(KEY_3)
	check("되살아나는 적", lab._live.size() == 3)
	await stand(68.5)
	game.add_hp(100)
	await wait(200)
	check("공격 끄면 안 다침", game.hp == game.max_hp)
	await key(KEY_4)
	await wait(240)
	check("공격 켜면 덤벼듦", game.hp < game.max_hp, "체력 %.0f" % game.hp)
	await wait(900)
	check("쓰러지지 않음", game.hp > 0 and p.state != 4, "체력 %.0f" % game.hp)
	await key(KEY_4)
	await key(KEY_5)
	await wait(60)
	check("적 바꾸기", lab._live.size() == 3 and lab._live[0].kind == "guard")
	await stand(73.0)
	game.weapon = "hammer"
	p.equip("hammer")
	var had: int = game.kills
	for i in 8:
		p._face(1)
		p._want.attack = 0.1
		await wait(45)
		if i == 0:
			await snap()
	check("쓰러뜨리기", game.kills > had, "%d마리" % (game.kills - had))
	await wait(120)
	check("다시 나타남", lab._live.size() == 3)
	await key(KEY_1)
	check("범위 끄기", not lab.boxes)
	await key(KEY_2)
	p.place(main.room.get_node("Doors").get_child(0).position)
	await wait(20)
	await up()
	await wait(90)
	check("준비 장소로 돌아가기", main.room.title == "준비 장소" and Engine.time_scale == 1.0)
	await key(KEY_F10)
	await wait(90)
	check("F10으로 시험장", main.room.lab)
