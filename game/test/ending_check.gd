extends "res://test/tale_check.gd"
## 실전의 마왕을 쓰러뜨렸을 때: 처음이면 엔딩, 다시 깨면 결과 판만 나온다. 찍으면서 상태를 확인한다.
## godot --path game --fixed-fps 60 -s test/ending_check.gd -- 폴더=… [다시] [건너뛰기]
var opt := {}
var game: Node
var bad := 0

func check(what: String, ok: bool, more: Variant = "") -> void:
	bad += int(not ok)
	print(what, " ", "됨" if ok else "← 틀림", " ", more)

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	dir = opt.get("폴더", "")
	await process_frame
	game = root.get_node("Game")
	for what in ["told", "tale", "trained", "cleared"]:
		game.saved[what] = true
	game.saved.ended = opt.has("다시")
	game.saved.hard_cleared = true # 엔딩이 생기기 전에 실전을 깬 저장도 엔딩을 한 번은 본다
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "boss3"
	root.add_child(main)
	game.hard = true
	game.spent = 1754.0
	game.kills = 241
	game.bag = [{id = "hammer", level = 4, wait = 0.0}, {id = "dagger", level = 4, wait = 0.0}]
	main.room.get_node("Doors").get_child(0).set_way("end", "camp") # 방을 연 뒤에 실전으로 바꿨으므로
	for i in 400:
		await process_frame
		if main.room.alive.size() == 1 and main.room.alive[0].mode == 1:
			break
	var king: Node = main.room.alive[0]
	main.player.invincible = 99.0
	king._die(Vector2.ZERO)
	check("본모습", king.lives == 0)
	await wait(150)
	if opt.has("자리"):
		king.position.x = float(opt["자리"]) * 64
	main.player.place(Vector2(king.position.x - 230, main.player.position.y))
	await wait(20)
	var had: int = game.saved.eyes
	king._die(Vector2(300, -100))
	if opt.has("다시"):
		await again()
	else:
		await first(had)
	print("엔딩 확인: 잘못 ", bad)
	quit(bad)

func first(had: int) -> void:
	check("엔딩 시작", main.cut != null and main.cut.has_method("look") and not main.hud.visible and not main.player.control)
	var t := 0
	while main.tale == null and t < 1500:
		if opt.has("건너뛰기") and t == 70:
			await key(KEY_ESCAPE)
		await process_frame
		t += 1
		if t % 36 == 0 and not opt.has("건너뛰기"):
			await snap()
	check("두루마리까지", main.tale != null, "%.1f초" % (t / 60.0))
	check("눈구슬", game.saved.eyes == had + 40, [had, game.saved.eyes])
	if main.tale == null:
		return
	check("장면 셋과 끝", main.tale.pages.size() == 3 and main.tale.titled and main.tale.record.size() == 3, main.tale.record)
	await wait(130)
	for i in 4:
		if opt.has("건너뛰기"):
			await key(KEY_ESCAPE)
			break
		await wait(230 if i == 3 else 60)
		if i == 3:
			await snap()
		await key(KEY_X)
		await wait(30)
		await snap()
		if i < 3:
			await key(KEY_X)
			await wait(80)
	if not opt.has("건너뛰기") and main.tale and not main.tale._closing:
		await key(KEY_X)
	for i in 300:
		await process_frame
		if main.room.name == "Camp" and not main._moving:
			break
	check("준비 장소로", main.room.name == "Camp" and main.hud.visible, main.room.name)
	check("아침", main.sky.dawn == 1.0)
	check("기록", game.saved.ended and game.saved.hard_cleared)
	check("새 대사", main.hud.talking())
	await wait(70)
	await snap()
	while main.hud.talking():
		await key(KEY_X)
		await wait(4)
	check("조작", main.player.control and main.cut == null and main.tale == null)
	var folks: Array = main.room.get_children().filter(func(n: Node) -> bool: return n.get("who") != null)
	check("마을 눈까리", folks.size() == 4, folks.map(func(n: Node) -> Vector2: return (n.position / 64).snappedf(0.1)))
	for one: Node in folks:
		main.player.place(one.position + Vector2(-80, 0))
		main.camera.position = main._target()
		await wait(40)
		await snap()
		check("말풍선 " + one.who, one._near and one._said == 0)
	main.go("lab", "lab")
	await wait(80)
	check("시험장은 밤", main.sky.dawn == 0.0 and main.room.name == "Lab")
	main.go("camp", "camp")
	await wait(80)
	check("돌아와도 아침", main.sky.dawn == 1.0 and not main.hud.talking())

func again() -> void:
	check("엔딩 없음", main.cut == null and not main._moving)
	for i in 30:
		await wait(10)
		if main.room.done:
			break
	await wait(60)
	await snap()
	var door: Node = main.room.get_node("Doors").get_child(0)
	check("빛이 보인다", door.opened and door.kind == "end", door.kind)
	main.player.control = true
	main.player.place(door.position)
	await wait(20)
	await key(KEY_UP)
	await wait(20)
	check("결과 판", main.hud.win and main.cut == null and main.tale == null)
	await snap()
	await key(KEY_X)
	await wait(90)
	check("준비 장소로", main.room.name == "Camp" and main.sky.dawn == 1.0 and main.player.control and not main.hud.talking(), main.room.name)
	await snap()
