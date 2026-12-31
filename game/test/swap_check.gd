extends SceneTree
## 교체 스킬과 두 무기·물약·영구 성장 규칙을 확인한다. godot --headless --path game --fixed-fps 60 -s test/swap_check.gd -- 묶음=무기|규칙|성장 [무기=…] [강화=…] [폴더=…]
var game: Node
var main: Node
var p: Node
var opt := {}
var bad := 0
var shot := 0
var sum := 0.0
var FLOOR := 16 * 64.0

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "shop1"
	root.add_child(main)
	p = main.player
	game.damaged.connect(func(_m: Node, d: float) -> void: sum += d)
	await wait(50)
	match opt.get("묶음", "무기"):
		"무기": await weapons()
		"규칙": await rules()
		"성장": await growth()
	print("%s 확인: 잘못 %d" % [opt.get("묶음", "무기"), bad])
	quit()

func check(what: String, ok: bool, more: Variant = "") -> void:
	bad += int(not ok)
	print("%s %s %s" % [what, "됨" if ok else "← 틀림", more])

func wait(n: int) -> void:
	for i in n:
		await physics_frame

func tap(action: String) -> void:
	Input.action_press(action)
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await wait(2)
	Input.action_release(action)

func foe(x: float) -> Node:
	main.room.summon("basic", Vector2(x, FLOOR))
	var m: Node = main.room.alive.back()
	m.hp = 100000.0
	m.calm = true
	m.info.speed = 0.001
	return m

func clear() -> void:
	for m: Node in main.room.alive.duplicate():
		main.room.alive.erase(m)
		m.queue_free()
	await wait(3)

func weapons() -> void:
	for id: String in (String(opt["무기"]).split("+") if opt.has("무기") else load("res://player/weapons.gd").LIST):
		await clear()
		p.place(Vector2(2100, FLOOR))
		p._face(1)
		foe(2210)
		foe(2330)
		foe(1960)
		await wait(40)
		sum = 0.0
		game.hand = 0
		game.bag = [{id = "sword" if id != "sword" else "spear", level = 0, wait = 0.0}, {id = id, level = int(opt.get("강화", "0")), wait = 0.0}]
		p.equip(game.weapon)
		game.swap_wait = 0.0
		p.invincible = 0.0
		await wait(3)
		await tap("swap")
		check("%s 교체 동작" % id, p.rig.current == &"swap" and game.weapon == id, p.rig.current)
		check("%s 교체 중 무적" % id, p.invincible > 0.2, p.invincible)
		var frames := 0
		for i in 170:
			await wait(1)
			if p.rig.current == &"swap":
				frames += 1
			if opt.has("폴더") and i % 5 == 0 and i < 70:
				await process_frame
				shot += 1
				root.get_texture().get_image().save_jpg("%s/%s_%03d.jpg" % [opt["폴더"], id, shot])
		check("%s 피해" % id, sum > 80, "세 마리 합계 %d, 동작 %d프레임" % [sum, frames])

func rules() -> void:
	check("처음 무기 하나", game.bag.size() == 1 and game.weapon == "sword")
	await tap("swap")
	check("하나뿐이면 안 바뀜", game.weapon == "sword" and p.rig.current != &"swap")
	var goods: Array = main.room.get_children().filter(func(n: Node) -> bool: return "goods" in n and n.goods and n.kind == "weapon")
	game.coins = 500
	var first: Node = goods[0]
	var want: String = first.weapon
	p.place(first.position + Vector2(0, 60))
	await wait(20)
	await tap("interact")
	await wait(5)
	check("산 무기를 새로 듦", game.bag.size() == 2 and game.weapon == want, game.bag)
	check("진열대가 빔", not is_instance_valid(first) or first.is_queued_for_deletion())
	game.level = 2
	game.hand = 0
	check("강화는 무기마다 따로", game.level == 0 and game.bag[1].level == 2, game.bag)
	game.hand = 1
	p.equip(game.weapon)
	var second: Node = goods[1]
	var id2: String = second.weapon
	p.place(second.position + Vector2(0, 60))
	await wait(20)
	await tap("interact")
	await wait(5)
	check("셋째 무기는 손에 든 것과 바뀜", game.bag[1].id == id2 and game.bag[1].level == 0 and game.bag[0].id == "sword", game.bag)
	check("내려놓은 무기는 강화한 채로", second.weapon == want and second.grade == 2 and second.price == 0)
	game.main.room.safe = false
	game.swap_wait = 0.0
	await wait(20)
	await tap("swap")
	check("교체 대기 시작", game.swap_wait > 7.0, game.swap_wait)
	await wait(70)
	await tap("swap")
	check("대기 중에는 안 바뀜", game.weapon == "sword", game.weapon)
	game.main.room.safe = true
	game.hp = 30.0
	game.max_hp = 200.0
	game.potions = 1
	await tap("potion")
	check("물약은 고정된 만큼", is_equal_approx(game.hp, 70.0) and game.potions == 0, game.hp)
	await wait(12)
	await tap("potion")
	check("없으면 못 마심", is_equal_approx(game.hp, 70.0))
	var heal: Node = main.room.get_children().filter(func(n: Node) -> bool: return "goods" in n and n.goods and n.kind == "heal")[0]
	p.place(heal.position + Vector2(0, 60))
	for i in 5:
		await wait(24)
		await tap("interact")
	check("물약은 세 개까지", game.potions == 3, game.potions)

func growth() -> void:
	check("시험에서는 저장하지 않음", not game.keep)
	var G: Script = load("res://core/growth.gd")
	check("구슬이 없으면 못 삼", not G.buy("power"))
	game.saved.eyes = 5000
	for id: String in G.LIST:
		while G.buy(id):
			pass
	check("체력 +50", game.max_hp == 150.0, game.max_hp)
	check("공격력 +25%", is_equal_approx(game.power, 1.25), game.power)
	check("시작 무기 둘, +2강", game.bag.size() == 2 and game.bag[0].level == 2 and game.bag[1].level == 2, game.bag)
	check("물약 3개로 시작, 5개까지", game.potions == 3 and game.max_potions() == 5)
	game.take_weapon("bow", 0)
	check("얻는 무기는 강화 안 됨", game.bag[0].level == 0, game.bag)
	game.hp = 5.0
	p.invincible = 0.0
	p.hurt(50, p.position.x + 10)
	check("예비 전원으로 되살아남", game.hp == 30.0 and p.state != 4, game.hp)
	await wait(150)
	p.invincible = 0.0
	p.hurt(90, p.position.x + 10)
	check("두 번째는 쓰러짐", game.hp <= 0.0 and p.state == 4)
	var total := 0
	for id: String in G.LIST:
		for c: int in G.LIST[id][2]:
			total += c
	print("성장 전체 값 ", total)
