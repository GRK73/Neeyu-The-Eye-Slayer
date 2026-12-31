extends SceneTree
## 권갑의 튕겨내기를 확인한다. godot --headless --path game --fixed-fps 60 -s test/parry_check.gd -- 묶음=근접|탄환|보스|규칙|구덩이 [폴더=…]
var game: Node
var main: Node
var p: Node
var bad := 0
var dir := ""
var shot := 0
var dealt := {}

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	var part := "근접"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("묶음="):
			part = a.get_slice("=", 1)
		if a.begins_with("폴더="):
			dir = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "f6" if part == "구덩이" else "shop3"
	root.add_child(main)
	p = main.player
	game.damaged.connect(func(m: Node, v: float) -> void: dealt[m] = dealt.get(m, 0.0) + v)
	await wait(50)
	match part:
		"근접":
			for kind: String in ["basic", "worm", "guard", "bat", "horn", "bite", "spider"]:
				for toward: bool in [true, false]:
					await one(kind, 150.0 if kind == "bite" else 80.0 if kind == "spider" else 95.0, toward)
			await one("bomb", 80.0, true)
		"탄환":
			for gap: float in [300.0, 560.0]:
				for kind: String in ["laser", "wizard", "flower", "cry"]:
					if kind != "cry" or gap < 400:
						await one(kind, gap, true)
			await spike()
			await surge()
		"보스":
			for q: Array in [["boss1", "bite", 260], ["boss1", "crush", 300], ["boss1", "charge", 500], ["boss2", "thrust", 230], ["boss2", "gate", 420], ["boss3", "gaze", 420], ["boss3", "rings", 420], ["boss3", "stomp", 420], ["boss3", "step", 420], ["knight", "combo", 180], ["archer", "aim", 420], ["warrior", "chop", 200], ["warrior", "throw", 420], ["mage", "ice", 420], ["assassin", "dash", 400], ["assassin", "smoke", 300]]:
				await boss(q[0], q[1], q[2])
		"구덩이":
			await pits()
		"규칙":
			await rules()
	print("튕겨내기 %s 확인: 잘못 %d" % [part, bad])
	quit()

func check(what: String, ok: bool, more := "") -> void:
	bad += int(not ok)
	print("%s %s %s" % [what, "됨" if ok else "틀림", more])

func wait(n: int) -> void:
	for i in n:
		await physics_frame

func snap() -> void:
	if dir:
		await process_frame
		shot += 1
		root.get_texture().get_image().save_jpg("%s/p_%03d.jpg" % [dir, shot])

func reset(weapon := "glove") -> void:
	for m: Node in main.room.alive.duplicate():
		main.room.alive.erase(m)
		m.queue_free()
	for s: Node in get_nodes_in_group("shots"):
		s.queue_free()
	await wait(2)
	dealt.clear()
	game.weapon = weapon
	p.equip(weapon)
	p.place(Vector2(800, 1024))
	p._face(1)
	p.dash_wait = 0.0
	p.invincible = 0.0
	game.hp = game.max_hp
	await wait(4)

func foe(kind: String, gap: float) -> Node:
	main.room.summon(kind, Vector2(800 + gap, 1024))
	var m: Node = main.room.alive.back()
	m.hp = 100000.0
	m.info.hp = 100000.0
	return m

## 지금 막 닿으려는 공격이 있나
func threat(m: Node, only_shot: bool) -> bool:
	for s: Node in get_nodes_in_group("shots"):
		if s.position.distance_to(p.center()) < 150:
			return true
	if only_shot or m == null or m.mode != m.ATTACK:
		return false
	if m.info.has("hit"):
		return m.time > m.info.hit[0] - 0.07
	return {laser = m.time > 0.92, bomb = m.time > 0.93}.get(m.kind, false)

func act(m: Node, face: int, only_shot := false, limit := 420) -> Dictionary:
	var out := {tried = false, parried = false, hp = game.hp, back = false, x0 = 0.0, x1 = 0.0}
	for i in limit:
		if not out.tried and threat(m if is_instance_valid(m) else null, only_shot):
			p._face(face)
			p._want.dash = 0.1
			out.tried = true
			out.x0 = p.position.x
		await wait(1)
		for s: Node in get_nodes_in_group("shots"):
			out.back = out.back or s.back
		if p._counter:
			if not out.parried:
				out.parried = true
				out.x1 = p.position.x
				for k in 26:
					await wait(1)
					if k % 2 == 0:
						await snap()
				break
		elif out.tried and p._parry_left <= 0.0:
			break
	await wait(20)
	out.lost = out.hp - game.hp
	return out

func one(kind: String, gap: float, toward: bool, only_shot := false) -> void:
	await reset()
	var m := foe(kind, gap)
	if only_shot:
		m.info.erase("hit")
	for i in 60: # 바로 덤비게 한다
		m._wait = minf(m._wait, 0.0)
		await wait(1)
		if m.mode == m.ATTACK:
			break
	var o := await act(m, 1 if toward else -1, only_shot)
	var hurt: float = dealt.get(m, 0.0)
	check("%s %.0f %s" % [kind, gap, "앞으로" if toward else "뒤로"], o.tried and o.parried and o.lost == 0 and (hurt > 25 or kind == "bomb"), "시도 %s 튕김 %s 피해 %.0f 되돌림 %s 잃음 %.0f 자리 %.0f→%.0f" % [o.tried, o.parried, hurt, o.back, o.lost, o.x0, o.x1])

func spike() -> void:
	await reset()
	var m := foe("horn", 420.0)
	m.calm = true
	m.info.speed = 0.001
	await wait(40)
	load("res://world/shot.gd").fire("spike", Vector2(1150, 1024), Vector2(-420, 0), {by = m, can_cut = false, radius = 20.0, damage = 9, life = 1.6, size = 0.9})
	var o := await act(m, 1, true)
	check("뿔눈이 충격파", o.parried and o.back and o.lost == 0 and dealt.get(m, 0.0) > 45, "피해 %.0f" % dealt.get(m, 0.0))

func surge() -> void:
	await reset()
	var m := foe("horn", 420.0)
	m.calm = true
	m.info.speed = 0.001
	await wait(40)
	load("res://world/shot.gd").fire("surge", Vector2(1150, 1024), Vector2(-420, 0), {by = m, can_cut = false, radius = 140.0, damage = 9, life = 1.6})
	var o := await act(m, 1, true)
	check("보스의 큰 충격파", o.parried and o.back and o.lost == 0 and dealt.get(m, 0.0) > 45, "튕김 %s 되돌림 %s 잃음 %.0f 피해 %.0f" % [o.parried, o.back, o.lost, dealt.get(m, 0.0)])

func boss(kind: String, n: String, gap: float) -> void:
	await reset()
	var b: Node = load("res://mobs/boss.gd").make(kind)
	b.position = Vector2(800 + gap, 1024)
	main.room.add_child(b)
	main.room.alive.append(b)
	await wait(4)
	b.hp = 100000.0
	b.info.hp = 100000.0
	b.set("_wait", 99.0)
	for i in 200:
		b._wait = 99.0
		await wait(1)
		if b.mode == b.MOVE:
			break
	b.position.x = p.position.x + gap
	b._turn(-1)
	b._begin(n)
	# 돌진을 알맞은 때에 쓰기 어려우니, 공격이 닿기 직전까지 기다린다
	var start: float = {bite = 0.52, crush = 0.93, charge = 0.7, thrust = 0.36, gaze = 0.9, combo = 0.38, chop = 0.64, smoke = 1.2}.get(n, 9.0)
	var tried := false
	var parried := false
	var hp: float = game.hp
	for i in 260:
		if not tried and (b.time > start and b.mode == b.ATTACK or get_nodes_in_group("shots").any(func(s: Node) -> bool: return s.position.distance_to(p.center()) < 150) or get_nodes_in_group("dangers").any(func(d: Node) -> bool: return d.damage > 0 and d.wait - d._age < 0.06)):
			p._face(1)
			p._want.dash = 0.1
			tried = true
		if not tried and p.dash_wait > 0.0:
			p.dash_wait = 0.0
		await wait(1)
		if p._counter:
			parried = true
			await wait(34)
			break
		if tried and p._parry_left <= 0.0 and p.state != p.DASH:
			tried = false # 놓쳤으면 다시
			p.dash_wait = 0.0
	check("%s %s" % [kind, n], parried and dealt.get(b, 0.0) > 25 and hp == game.hp, "피해 %.0f 잃음 %.0f 상태 %s" % [dealt.get(b, 0.0), hp - game.hp, b.mode])

func rules() -> void:
	await reset()
	var m := foe("basic", 95.0)
	m._wait = 0.0
	for i in 90:
		await wait(1)
	check("돌진하지 않으면 그대로 맞는다", game.hp < game.max_hp)
	await reset("sword")
	m = foe("basic", 95.0)
	var o := await act(m, 1)
	check("다른 무기는 피하기만 한다", o.tried and not o.parried and o.lost == 0 and dealt.get(m, 0.0) == 0)
	await reset()
	m = foe("basic", 300.0)
	m.calm = true
	await wait(30)
	p._want.dash = 0.1
	await wait(30)
	check("공격이 없으면 그냥 돌진", not p._counter and p.position.x > 1000 and dealt.is_empty())
	await reset()
	p._want.dash = 0.1
	await wait(3)
	p.hurt(5, 0.0)
	check("구덩이·웅덩이는 튕겨내지 않는다", not p._counter)
	# 다친 뒤에도, 스킬 쓰는 중에는 스킬이 끊기지 않는다
	await wait(60)
	await reset()
	m = foe("basic", 95.0)
	m.calm = true
	await wait(30)
	p._want.dash = 0.1
	await wait(3)
	var before: float = p.dash_wait
	p.hurt(5, m.position.x, m)
	check("반격 뒤에도 돌진은 바로 못 쓴다", p._counter and p.dash_wait > 0.5, "%.2f %.2f" % [before, p.dash_wait])
	p._want.attack = 0.0
	var top := 0.0
	for i in 60:
		p._want.attack = 0.1
		await wait(1)
		top = maxf(top, 1024 - p.position.y)
	check("반격에 이어 공중 연타", top > 60 and dealt.get(m, 0.0) > 45, "높이 %.0f 피해 %.0f" % [top, dealt.get(m, 0.0)])
	# 멀리 있는 적과 튕겨낸 탄환의 임자가 이미 죽은 경우
	await reset()
	var s: Node = load("res://world/shot.gd").fire("orb", Vector2(1000, 960), Vector2(-500, 0), {damage = 5.0, size = 0.55})
	p._want.dash = 0.1
	await wait(14)
	check("임자 없는 탄환도 튕겨낸다", p._counter and (not is_instance_valid(s) or s.back))

## 구덩이 바로 건너편의 적을 반격하면 구덩이 위가 아니라 땅에 내려선다
func pits() -> void:
	for c: Node in main.room.get_children(): # 불 석상에 데면 헷갈린다
		if c.name.begins_with("Trap"):
			c.free()
	main.room.done = true
	for pit: Array in [[19, 22], [36, 39]]:
		for side: int in [-1, 1]:
			for past: float in [40.0, 150.0, 260.0]:
				await reset()
				var from: float = (pit[0] if side < 0 else pit[1]) * 64.0 + side * 70
				p.place(Vector2(from, 14.5 * 64))
				p._face(-side)
				await wait(40)
				main.room.summon("basic", Vector2((pit[1] if side < 0 else pit[0]) * 64.0 - side * past, 14.5 * 64))
				var m: Node = main.room.alive.back()
				m.hp = 100000.0
				m.calm = true
				m.info.speed = 0.001
				await wait(60)
				game.hp = game.max_hp
				p._parry_left = 0.2
				p.hurt(5, m.position.x, m)
				var x: float = p.position.x
				var c: bool = p._counter
				await wait(90)
				check("구덩이 %s %d %.0f" % [pit, side, past], c and p.is_on_floor() and game.hp == game.max_hp and dealt.get(m, 0.0) > 25, "%.0f→%.0f 적 %.0f 피해 %.0f 체력 %.0f" % [from, x, m.position.x if is_instance_valid(m) else 0.0, dealt.get(m, 0.0), game.hp])
