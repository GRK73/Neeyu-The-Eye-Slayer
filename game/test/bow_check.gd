extends SceneTree
## 활 차징과 지팡이 2타를 시험장에서 잰다. 폴더=…를 주면 화면도 남긴다. godot --headless --path game --fixed-fps 60 -s test/bow_check.gd
var game: Node
var main: Node
var p: Node
var lab: Node
var dir := ""
var bad := 0
var n := 0

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "lab"
	root.add_child(main)
	p = main.player
	lab = main.room.get_node("Lab")
	lab.boxes = dir == ""
	await run()
	print("활·지팡이 확인: 잘못 ", bad)
	quit(bad)

func wait(frames: int) -> void:
	for i in frames:
		await physics_frame

func check(what: String, ok: bool, more := "") -> void:
	bad += int(not ok)
	print(what, " ", "됨" if ok else "← 잘못", " ", more)

func snap() -> void:
	if dir:
		await process_frame
		var im := root.get_texture().get_image()
		im.resize(1200, 675)
		im.save_jpg("%s/%03d.jpg" % [dir, n], 0.9)
		n += 1

func press(action: String, down: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)

func stand(id: String, x: float, y := 17.0) -> void:
	for a: String in ["attack", "left", "right", "dash"]:
		press(a, false)
	await wait(110)
	game.weapon = id
	p.place(Vector2(x * 64, y * 64 - 2))
	p.equip(id)
	p._face(1)
	p.dash_wait = 0.0
	main.camera.position = main._target()
	await wait(20)

func bolts() -> Array:
	return get_nodes_in_group("bolts")

func run() -> void:
	await wait(40)
	for held: int in [3, 6, 14, 30, 40, 70]:
		await stand("bow", 35.5)
		var hits_before: float = lab._clock
		press("attack", true)
		await wait(held)
		press("attack", false)
		var kind := ""
		var speed := 0.0
		var took := 0
		for i in 30:
			await physics_frame
			took += 1
			if bolts():
				kind = bolts()[0].kind
				speed = bolts()[0].velocity.length()
				break
		await wait(3)
		if held == 70:
			await snap()
		await wait(50)
		check("%d프레임 누르기" % held, kind == ("arrow" if held <= 14 else "charged") and lab._last_at > hits_before, "%s 초속 %.0f, 놓고 %d프레임 뒤 발사, %d번 합계 %.0f" % [kind, speed, took, lab.hits, lab.total])
	await stand("bow", 28)
	press("attack", true)
	press("right", true)
	await wait(24)
	await snap()
	await wait(20)
	var x0: float = p.position.x
	await wait(30)
	await snap()
	check("당기며 천천히 걷기", absf((p.position.x - x0) * 2 - 125) < 8 and p.charge_rate() >= 1.0, "초속 %.0f" % ((p.position.x - x0) * 2))
	press("right", false)
	press("left", true)
	await wait(20)
	await snap()
	check("당긴 채 돌아서기", p.facing == -1 and p.charge_rate() >= 1.0)
	press("left", false)
	press("dash", true)
	x0 = p.position.x
	await wait(3)
	check("돌진하면 차징 취소", p.state == 2 and p.charge_rate() < 0.0)
	await wait(40)
	check("취소하면 화살이 안 나감", bolts().is_empty() and absf(p.position.x - x0) > 200 and p.charge_rate() < 0.0, "돌진 거리 %.0f" % absf(p.position.x - x0))
	await stand("bow", 35.5)
	press("attack", true)
	await wait(40)
	p.invincible = 0.0
	p.hurt(1, p.position.x + 50)
	await wait(5)
	check("맞으면 차징이 풀림", p.charge_rate() < 0.0)
	await wait(40)
	for q: Array in [[27.5, 17.0, "가까이"], [34.0, 17.0, "네 칸"], [41.5, 17.0, "일곱 칸"], [50.0, 17.0, "발판 위 적"], [19.0, 17.0, "적이 멀 때"]]:
		await stand("staff", q[0], q[1])
		var foe: Node = p._front_foe(800.0)
		p._combo = 0
		p._combo_left = 1.0
		p._want.attack = 0.1
		var spots := []
		for i in 45:
			await physics_frame
			for b: Node in bolts():
				if b.kind == "pillar" and roundi(b.position.x) not in spots:
					spots.append(roundi(b.position.x))
			if spots.size() == 3 and spots[-1] is int:
				break
		await wait(5)
		await snap()
		await wait(40)
		check("지팡이 2타 " + q[2], spots.size() == 3 and (foe == null or absf(spots[0] - foe.position.x) < 8 and lab._clock - lab._last_at < 1.5), "적까지 %s, 솟은 곳 %s, %d번 합계 %.0f" % ["없음" if foe == null else str(roundi(foe.position.x - p.position.x)), str(spots.map(func(v: int) -> int: return v - roundi(p.position.x))), lab.hits, lab.total])
