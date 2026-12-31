extends "res://test/swap_check.gd"
## 무기 연계를 확인한다. godot --headless --path game --fixed-fps 60 -s test/link_check.gd -- 앞=sword [뒤=hammer+bow] [강화=…] [폴더=…]
## 앞 무기로 때리다 바꿔 들면 기운이 한 번 더 치는지, 마지막 타부터 이어지는지, 때리지 않고 바꾸면 보통 교체인지 본다.

func weapons() -> void:
	var W: Script = load("res://player/weapons.gd")
	for a: String in String(opt["앞"]).split("+"):
		var extra := []
		for b: String in (String(opt["뒤"]).split("+") if opt.has("뒤") else W.LIST):
			if b == a:
				continue
			var plain := await one(a, b, false)
			var link := await one(a, b, true)
			extra.append(link - plain)
		print("%s 연계가 더한 피해: %s" % [a, ", ".join(extra.map(func(v: float) -> String: return "%d" % v))])

func one(a: String, b: String, link: bool) -> float:
	await clear()
	for n: Node in get_nodes_in_group("bolts"):
		n.queue_free()
	p.place(Vector2(2000, FLOOR))
	p._face(1)
	main.room.summon("bite", Vector2(2130, FLOOR))
	var m: Node = main.room.alive.back()
	m.hp = 1e7
	m.calm = true
	m.info.speed = 0.001
	game.hand = 0
	game.bag = [{id = a, level = int(opt.get("강화", "0")), wait = 0.0}, {id = b, level = int(opt.get("강화", "0")), wait = 0.0}]
	p.equip(a)
	game.swap_wait = 0.0
	await wait(40)
	p.position.x = m.position.x - 130
	if link: # 진짜로 때려서 연계를 만든다
		for i in 240:
			if p.linked():
				break
			if i % 6 == 0:
				await tap("attack")
			else:
				await wait(1)
			if p.state == p.MOVE:
				p.position.x = m.position.x - 130
				p._face(1)
		check("%s → %s 연계 준비" % [a, b], p.linked())
	sum = 0.0
	await tap("swap")
	if link:
		check("%s → %s 연계 시작" % [a, b], not p._echo.is_empty() and p._echo.from == a and game.weapon == b)
	elif not p._echo.is_empty():
		check("%s → %s 때리지 않으면 보통 교체" % [a, b], false)
	var last := ""
	var hold := 0
	for i in 150:
		await wait(1)
		if opt.has("폴더") and link and i % 4 == 0 and i < 64:
			await process_frame
			shot += 1
			root.get_texture().get_image().save_jpg("%s/%s_%s_%03d.jpg" % [opt["폴더"], a, b, shot])
	if not link:
		return sum
	var got := sum
	# 다시 이어서: 마지막 타부터 나가는지
	game.swap_wait = 0.0
	p._streak = 3
	p._streak_left = 1.0
	p._prey = m
	game.hand = 0
	p.equip(a)
	p._streak = 3
	p._streak_left = 1.0
	await tap("swap")
	for i in 150:
		if p.rig.current != &"swap" and p.state == p.ATTACK:
			last = p.rig.current
			break
		if i % 3 == 0:
			await tap("attack")
		else:
			await wait(1)
	var list: PackedStringArray = p.rig.combos[b]
	check("%s → %s 마지막 타부터" % [a, b], last == list[-1] or last == "air_attack", last)
	return got
