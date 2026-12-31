extends SceneTree
## 눈총·권갑·쌍단검의 규칙을 확인한다. godot --headless --path game --fixed-fps 60 -s test/new_check.gd -- 무기=gun|glove|dagger [폴더=…]
var game: Node
var main: Node
var p: Node
var id := "gun"
var dir := ""
var shot := 0
var bad := 0

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("무기="):
			id = a.get_slice("=", 1)
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "shop3"
	root.add_child(main)
	p = main.player
	await wait(50)
	game.weapon = id
	p.equip(id)
	await call(id)
	print("%s 확인: 잘못 %d" % [id, bad])
	quit()

func check(what: String, ok: bool, more := "") -> void:
	bad += int(not ok)
	print("%s %s %s" % [what, "됨" if ok else "틀림", more])

func wait(n: int) -> void:
	for i in n:
		await physics_frame
		p.invincible = maxf(p.invincible, 0.05)

func snap(n: int, every := 3) -> void:
	for i in n:
		await wait(every)
		if dir:
			await process_frame
			shot += 1
			root.get_texture().get_image().save_jpg("%s/%s_%03d.jpg" % [dir, id, shot])

func foe(x: float, kind := "basic", look := -1) -> Node:
	main.room.summon(kind, Vector2(x, 16 * 64.0))
	var m: Node = main.room.alive.back()
	m.hp = 100000.0
	m.calm = true
	m.info.speed = 0.001 # 걸어오지 않게
	m.facing = look
	return m

func clear() -> void:
	for m: Node in main.room.alive.duplicate():
		main.room.alive.erase(m)
		m.queue_free()
	await wait(3)

func ready_at(x: float) -> void:
	await clear()
	p.place(Vector2(x, 16 * 64.0))
	p._face(1)
	p.dash_wait = 0.0
	p._combo_left = 0.0
	game.skill_wait = 0.0
	await wait(4)

func hurt(m: Node) -> float:
	return 100000.0 - m.hp

func gun() -> void:
	var got := []
	for gap: float in [90.0, 220.0, 380.0, 560.0]:
		await ready_at(700)
		p.ammo = 4
		var m := foe(700 + gap)
		await wait(30)
		p._want.attack = 0.1
		await wait(30)
		got.append(roundi(hurt(m)))
	check("가까울수록 아프다", got[0] > got[1] and got[1] > got[2] and got[3] == 0, str(got))
	await ready_at(900)
	p.ammo = 4
	var left := []
	var x: float = p.position.x
	for i in 3:
		p._want.attack = 0.1
		await wait(8)
		p._want.attack = 0.16
		await wait(14 if i < 2 else 34)
		left.append(p.ammo)
	check("네 발을 쓴다", left.back() == 0, "%s, 밀린 거리 %.0f" % [left, x - p.position.x])
	p._want.attack = 0.1
	await wait(4)
	check("빈 총이면 장전 동작", p.rig.current == &"reload")
	await wait(24)
	check("장전됨", p.ammo == 4)
	await wait(40)
	p.ammo = 0
	p.dash_wait = 0.0
	p._want.dash = 0.1
	await wait(3)
	check("돌진하면 바로 장전", p.ammo == 4)
	await wait(60)
	p.ammo = 4
	var ground: float = p.position.y
	p._want.jump = 0.1
	await wait(16)
	var top := 0.0
	for i in 90:
		if i % 14 == 0 and p.ammo > 0:
			p._want.attack = 0.1
		await wait(1)
		top = maxf(top, ground - p.position.y)
	check("공중에서 쏘면 뜬다", top > 330, "가장 높이 %.0f" % top)
	for strong in [0, 3]:
		await ready_at(700)
		game.level = strong
		var a := foe(1000)
		var b := foe(1090)
		var c := foe(1330)
		await wait(30)
		p._want.skill = 0.1
		if strong and dir:
			await snap(30)
		await wait(110)
		check("포탄 +%d" % strong, hurt(a) > 40 and hurt(b) > 30, "%d %d %d" % [hurt(a), hurt(b), hurt(c)])
	game.level = 0

func glove() -> void:
	await ready_at(700)
	var m := foe(790)
	await wait(30)
	var seen := {}
	var high := 0.0
	var mine := 0.0
	var y: float = m.position.y
	for i in 170:
		p._want.attack = 0.1
		await wait(1)
		if dir and i % 4 == 0 and i < 130:
			await snap(1, 0)
		seen[String(p.rig.current)] = true
		high = maxf(high, y - m.position.y)
		mine = maxf(mine, y - p.position.y)
	check("연타 → 어퍼컷 → 공중", seen.has("attack4") and seen.has("air_attack") and high > 90 and mine > 60, "적 %.0f 니유 %.0f 합계 %d" % [high, mine, hurt(m)])
	await wait(80)
	await ready_at(500)
	m = foe(860)
	await wait(30)
	p._want.dash = 0.1
	await wait(8)
	p._want.attack = 0.16
	await wait(8)
	check("돌진 뒤 바로 어퍼컷", p.rig.current == &"attack4" and hurt(m) >= 0)
	await wait(12)
	check("그 어퍼컷이 맞음", hurt(m) > 0, "%d" % hurt(m))
	for strong in [0, 3]:
		await wait(60)
		await ready_at(700)
		game.level = strong
		m = foe(780)
		var far := foe(1300)
		await wait(30)
		p._want.skill = 0.1
		if strong and dir:
			await snap(28)
		await wait(130)
		check("스킬 +%d" % strong, hurt(m) > 60 and (hurt(far) > 0) == (strong > 0), "가까이 %d 멀리 %d" % [hurt(m), hurt(far)])
	game.level = 0

func dagger() -> void:
	var both := []
	for look: int in [-1, 1]:
		await ready_at(700)
		var m := foe(790, "flower", look)
		await wait(30)
		m.set_physics_process(false) # 돌아서지 못하게 세워 둔다
		m.facing = look
		p._want.attack = 0.1
		await wait(14)
		both.append(hurt(m))
	check("등 뒤가 더 아프다", both[1] > both[0] * 1.3 and both[0] > 0, "앞 %.1f 뒤 %.1f" % both)
	await ready_at(700)
	var m := foe(790)
	await wait(30)
	var seen := {}
	var n := 0
	var end := 0
	while end == 0 and n < 200:
		p._want.attack = 0.1
		await wait(1)
		if dir and n % 3 == 0:
			await snap(1, 0)
		n += 1
		seen[String(p.rig.current)] = true
		if seen.has("attack5") and p.rig.current == &"attack1":
			end = n
	check("다섯 번 이어 베기", seen.has("attack5"), "한 바퀴 %d프레임, 피해 %d" % [end, hurt(m)])
	await wait(60)
	await ready_at(600)
	m = foe(740)
	await wait(30)
	p._want.dash = 0.1
	await wait(20)
	var cut := hurt(m)
	p._face(-1)
	p._want.attack = 0.1
	await wait(9)
	check("돌진 뒤 등을 친다", hurt(m) - cut > 9.0, "%.1f" % (hurt(m) - cut))
	check("돌진으로 뚫고 지나가며 벤다", hurt(m) > 0 and p.position.x > m.position.x, "피해 %d, %.0f → %.0f" % [hurt(m), m.position.x, p.position.x])
	for q: Array in [[0, 3], [3, 3], [0, 1], [0, 0]]:
		await wait(60)
		await ready_at(700)
		game.level = q[0]
		var all := []
		for i in q[1]:
			all.append(foe(900 + i * 170))
		await wait(30)
		p._want.skill = 0.1
		if q[0] and dir:
			await snap(26)
		await wait(120)
		var line := all.map(func(e: Node) -> int: return roundi(hurt(e)))
		check("스킬 +%d, 적 %d" % q, line.all(func(v: int) -> bool: return v > 0) and p.is_on_floor() and p.position.y < 1100, "%s x %.0f" % [line, p.position.x])
	game.level = 0
