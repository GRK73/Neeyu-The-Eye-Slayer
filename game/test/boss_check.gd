extends SceneTree
## 군단장과 보스의 공격을 하나씩 시킨다. godot --headless --path game --fixed-fps 60 -s test/boss_check.gd -- 묶음=knight+archer [공격=dash] [하드] [폴더=… 간격=6]
## 가만히 서 있을 때 잃는 체력과 걸린 시간을 적는다. 폴더를 주면 화면을 찍는다.
var game: Node
var main: Node
var p: Node
var opt := {}
var bad := 0
var shot := 0
var brain: RefCounted = load("res://test/dodge.gd").new()

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	for kind: String in String(opt["묶음"]).split("+"):
		await all(kind)
	print("%s 확인: 잘못 %d" % [opt["묶음"], bad])
	quit()

func wait(n: int) -> void:
	for i in n:
		await physics_frame

func all(kind: String) -> void:
	if main:
		main.free()
	main = load("res://core/main.tscn").instantiate()
	main.first_room = kind if kind.begins_with("boss") else "elite%d" % int(opt.get("장", "1"))
	game.met = load("res://core/game.gd").CAPTAINS.filter(func(id: String) -> bool: return id != kind)
	root.add_child(main)
	p = main.player
	game.met.clear()
	main.room.free()
	game.met = Array(load("res://core/game.gd").CAPTAINS).filter(func(id: String) -> bool: return id != kind)
	main.room = null
	main._enter(main.first_room, "elite")
	game.hard = opt.has("하드")
	game.max_hp = 1000.0
	await wait(110)
	var b: Node = main.room.alive[0]
	if b.kind != kind:
		bad += 1
		print(kind, " 대신 ", b.kind)
	b.calm = true
	b.hp = 100000.0
	b.info.hp = 100000.0
	var forms := [false, true] if kind == "boss3" else [false]
	for second: bool in forms:
		if second:
			b._die(Vector2.ZERO)
			await wait(150)
			b.hp = 100000.0
			b.info.hp = 100000.0
		for id: String in b._moves():
			if opt.has("공격") and id not in String(opt["공격"]).split("+") or second and b.MOVES.has(id) and not opt.has("공격"):
				continue
			await one(b, id, 2 if second else 1)

func one(b: Node, id: String, form: int) -> void:
	for i in 120: # 앞 공격이 끝나기를 기다린다
		if b.mode == b.MOVE and get_nodes_in_group("dangers").is_empty() and get_nodes_in_group("shots").is_empty():
			break
		await wait(1)
	b.rage = opt.has("성남")
	b.position = Vector2(main.room.width() / 2 + 180, 1024)
	b.velocity = Vector2.ZERO
	p.place(Vector2(main.room.width() / 2 - 200, 1024))
	p.state = p.MOVE
	p.dash_wait = 0.0
	p.invincible = 0.0
	game.hp = 1000.0
	await wait(3)
	b._turn(-1)
	b._begin(id)
	var t := 0
	var hits := 0
	var last: float = game.hp
	var shots := 0
	while (b.mode != b.MOVE or not get_nodes_in_group("dangers").is_empty()) and t < 900:
		if opt.has("피하기"):
			brain.play(main, p)
		await wait(1)
		t += 1
		shots = maxi(shots, get_nodes_in_group("shots").size() + get_nodes_in_group("dangers").size())
		if game.hp < last:
			hits += 1
			last = game.hp
		if opt.has("폴더") and t % int(opt.get("간격", "8")) == 0:
			await process_frame
			shot += 1
			root.get_texture().get_image().save_jpg("%s/%s%d_%s_%03d.jpg" % [opt["폴더"], b.kind, form, id, shot])
	brain.rest()
	if opt.has("피하기"):
		print("%s %s 피하면서 %d번 맞아 %.0f %s" % [b.kind, id, hits, 1000 - game.hp, "← " + ", ".join(brain.notes) if hits else ""])
		brain.notes.clear()
		bad += int(hits > 0)
		return
	if t >= 900 or hits == 0:
		bad += 1
	print("%s %s 시간 %.1f초, 가만히 있으면 %d번 맞아 %.0f, 한꺼번에 %d개, 자리 %.0f %s" % [b.kind, id, t / 60.0, hits, 1000 - game.hp, shots, b.position.x / 64, "" if hits and t < 900 else "← 확인"])
