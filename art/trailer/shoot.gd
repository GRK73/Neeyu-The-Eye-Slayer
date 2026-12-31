extends "res://test/bot.gd"
## 트레일러에 쓸 장면을 찍는다. godot --path <게임 복사본> --write-movie x.avi --fixed-fps 60 -s shoot.gd -- 장면=w_sword
## 찍기 시작한 프레임을 "시작 N"으로 알려 준다. 장면을 주지 않으면 bot.gd처럼 스스로 싸운다(화면 표시는 감춘다)
## 싸움 장면 {방, x 칸, 무기 [이름…], 강화, 적 [[종류, 앞으로 몇 px, 체력]…], 누를 키 [[프레임, 동작, 누르고 있을 프레임]…], 렌즈}

const CUTS := {
	w_sword = {room = "f1", x = 9.0, bag = ["sword"], level = 1, foes = [["basic", 120, 60], ["basic", 200, 60], ["wizard", 330, 40], ["basic", 450, 30]], keys = [[2, "attack", 4], [18, "attack", 4], [34, "attack", 4], [56, "skill", 4]]},
	w_spear = {room = "elite1", x = 9.0, bag = ["spear"], level = 2, foes = [["basic", 190, 90], ["guard", 300, 60], ["basic", 390, 50], ["horn", 480, 60], ["basic", 570, 50]], keys = [[2, "attack", 4], [18, "attack", 4], [42, "skill", 4]]},
	w_hammer = {room = "c1", x = 9.0, bag = ["hammer"], level = 3, foes = [["basic", 90, 60], ["basic", 170, 60], ["bomb", 330, 60], ["basic", 430, 60], ["horn", 510, 60]], keys = [[2, "skill", 4], [60, "jump", 8], [74, "attack", 4]]},
	w_staff = {room = "elite2", x = 8.0, bag = ["staff"], level = 4, foes = [["bat", 330, 40], ["basic", 400, 50], ["basic", 500, 50], ["bat", 520, 40]], keys = [[2, "attack", 4], [18, "attack", 4], [34, "attack", 4], [54, "skill", 4]]},
	w_bow = {room = "t2", x = 7.0, bag = ["bow"], level = 1, foes = [["basic", 330, 50], ["guard", 430, 60], ["basic", 520, 50], ["horn", 610, 60]], keys = [[0, "attack", 34], [44, "skill", 4]]},
	w_gun = {room = "elite3", x = 8.0, bag = ["gun"], level = 2, foes = [["basic", 110, 40], ["cry", 200, 60], ["basic", 330, 60], ["basic", 430, 60], ["horn", 510, 50]], keys = [[2, "attack", 4], [22, "attack", 4], [48, "skill", 4]]},
	w_glove = {room = "elite2", x = 15.0, bag = ["glove"], level = 3, foes = [["guard", 90, 150], ["basic", 150, 90]], keys = [[0, "attack", 4], [12, "attack", 4], [24, "attack", 4], [40, "attack", 4], [52, "attack", 4], [64, "skill", 4]]},
	w_dagger = {room = "t8", x = 9.0, bag = ["dagger"], level = 4, foes = [["basic", 90, 90], ["basic", 210, 50], ["wizard", 320, 50], ["guard", 430, 50], ["bat", 270, 40]], keys = [[0, "attack", 3], [8, "attack", 3], [16, "attack", 3], [24, "attack", 3], [32, "attack", 3], [48, "skill", 4]]},
	l_sword = {room = "f3", x = 25.0, bag = ["dagger", "hammer"], link = true, lens = 1.45, foes = [["guard", 100, 260], ["basic", 190, 80], ["basic", 270, 80]], keys = [[0, "attack", 3], [8, "attack", 3], [24, "swap", 4], [64, "attack", 4]]},
	l_glove = {room = "elite2", x = 12.0, bag = ["sword", "glove"], link = true, lens = 1.45, foes = [["basic", 100, 200], ["guard", 170, 200], ["basic", 250, 90]], keys = [[0, "attack", 4], [24, "swap", 4], [60, "attack", 4]]},
	l_spear = {room = "elite3", x = 12.0, bag = ["hammer", "spear"], link = true, lens = 1.45, level = 3, foes = [["basic", 110, 200], ["horn", 190, 200], ["basic", 280, 120]], keys = [[0, "attack", 4], [32, "swap", 4], [64, "attack", 4]]},
	l_gun = {room = "boss2", x = 11.0, bag = ["gun", "bow"], link = true, lens = 1.45, level = 2, foes = [["basic", 120, 200], ["cry", 210, 200], ["basic", 300, 120]], keys = [[0, "attack", 4], [26, "swap", 4]]},
	l_staff = {room = "f6", x = 7.0, bag = ["bow", "staff"], link = true, lens = 1.45, level = 1, foes = [["basic", 170, 200], ["guard", 250, 200], ["basic", 340, 120]], keys = [[0, "attack", 4], [26, "swap", 4]]},
}
## 군단장과 마왕을 가까이서 {방, 누구, 기술, 사이 px, 렌즈, 니유의 무기와 누를 키, 비출 곳(니유와 적 사이에서 적 쪽으로 0~1), 앞서 흘려보낼 초}
const FACES := {
	c_knight = {room = "elite1", kind = "knight", move = "quake", gap = 330.0, bag = "sword", at = 0.75, keys = [[66, "jump", 14]]},
	c_archer = {room = "elite2", kind = "archer", move = "fan", gap = 430.0, bag = "dagger", at = 0.7, keys = [[40, "dash", 4]]},
	c_warrior = {room = "elite3", kind = "warrior", move = "leap", gap = 400.0, bag = "spear", at = 0.6, keys = [[70, "dash", 4]]},
	c_mage = {room = "elite2", kind = "mage", move = "orbs", gap = 360.0, bag = "gun", at = 0.7, keys = [[56, "attack", 4]]},
	c_assassin = {room = "elite3", kind = "assassin", move = "kunai", gap = 380.0, bag = "hammer", at = 0.65, keys = [[52, "jump", 14]]},
	c_king = {room = "boss3", kind = "boss3", move = "", gap = 520.0, bag = "sword", at = 1.0, keys = [], push = true},
	c_king2 = {room = "boss3", kind = "boss3b", move = "", gap = 520.0, bag = "sword", at = 1.0, keys = [], push = true},
}
var main: Node
var p: Node
var acting := false
var keep_lens := 1.0


func wait(n: int) -> void:
	for i in n:
		await physics_frame


func _initialize() -> void:
	seed(7)
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	keep_lens = float(opt.get("렌즈", "1"))
	if not opt.has("장면"):
		await super()
		return
	acting = true
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	await process_frame
	game = root.get_node("Game")
	game.saved.told = true
	game.saved.trained = true
	var id: String = opt["장면"]
	main = load("res://core/main.tscn").instantiate()
	main.first_room = CUTS[id].room if CUTS.has(id) else FACES[id].room if FACES.has(id) else {parry1 = "elite1", parry2 = "boss2"}.get(id, "camp")
	root.add_child(main)
	p = main.player
	if CUTS.has(id):
		await fight(CUTS[id])
	elif id.begins_with("parry"):
		await parry("warrior", "chop", 0.64, 200.0) if id == "parry1" else await parry("boss2", "thrust", 0.36, 230.0)
	elif FACES.has(id):
		await meet(FACES[id])
	elif id == "tale":
		await tale()
	elif id == "wake":
		await wake()
	elif id == "title":
		await title()
	quit()


func action() -> void:
	print("시작 ", Engine.get_process_frames())


func fight(c: Dictionary) -> void:
	main.room._wait = 999.0
	main.hud.visible = false
	main._lens = c.get("lens", 1.6)
	game.level = 0
	game.bag = c.bag.map(func(w: String) -> Dictionary: return {id = w, level = int(c.get("level", 4)), wait = 0.0})
	game.hand = 0
	p.equip(c.bag[0])
	await wait(3)
	var under: Dictionary = p.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(c.x * 64, main.room.get_node("Start").position.y - 350), Vector2(c.x * 64, 5000), 1))
	p.place(under.position)
	await wait(40)
	p._face(1)
	for f: Array in c.foes:
		var q := PhysicsRayQueryParameters2D.create(Vector2(p.position.x + f[1], p.position.y - 200), Vector2(p.position.x + f[1], p.position.y + 500), 1)
		var hit: Dictionary = p.get_world_2d().direct_space_state.intersect_ray(q)
		main.room.summon(f[0], (hit.position if hit else p.position + Vector2(f[1], 0)) - Vector2(0, 170 if f[0] == "bat" else 0))
		var m: Node = main.room.alive.back()
		m.info = m.info.duplicate()
		m.info.speed = m.info.speed * 0.3
		m.hp = f[2]
		m.calm = true
	main.room.last_wave = 99
	await wait(48)
	main.camera.position = main._target()
	game.hp = game.max_hp
	if c.get("link"):
		p._streak = 3
		p._streak_left = 2.0
		p._prey = main.room.alive[0]
	action()
	var last := 0
	for i in 150:
		for k: Array in c.keys:
			if i == k[0]:
				press(k[1], true)
			if i == k[0] + k[2]:
				press(k[1], false)
		p.invincible = maxf(p.invincible, 0.0)
		game.hp = game.max_hp
		await wait(1)


## 권갑으로 튕겨내고 반격한다
func parry(kind: String, move: String, start: float, gap: float) -> void:
	main.room._wait = 999.0
	main.hud.visible = false
	main._lens = 1.45
	game.level = 0
	game.bag = [{id = "glove", level = 3, wait = 0.0}]
	p.equip("glove")
	await wait(3)
	p.place(Vector2(12 * 64, main.room.get_node("Start").position.y))
	await wait(20)
	var b: Node = load("res://mobs/boss.gd").make(kind)
	b.position = p.position + Vector2(gap, 0)
	main.room.add_child(b)
	main.room.alive.append(b)
	await wait(4)
	b.hp = 100000.0
	for i in 200:
		b._wait = 99.0
		await wait(1)
		if b.mode == b.MOVE:
			break
	await wait(20)
	b.position.x = p.position.x + gap
	b._turn(-1)
	p._face(1)
	main.camera.position = main._target()
	action()
	b._begin(move)
	var tried := false
	for i in 170:
		if not tried and b.time > start and b.mode == b.ATTACK:
			p._want.dash = 0.1
			tried = true
		if tried and p._parry_left <= 0.0 and p.state != p.DASH and not p._counter and i < 90:
			tried = false
			p.dash_wait = 0.0
		if p._counter:
			b._wait = 99.0
		await wait(1)


func meet(c: Dictionary) -> void:
	main.room._wait = 999.0
	main.hud.visible = false
	main._lens = 1.6
	game.level = 0
	game.bag = [{id = c.bag, level = 3, wait = 0.0}]
	p.equip(c.bag)
	await wait(3)
	p.place(Vector2(13 * 64, main.room.get_node("Start").position.y))
	await wait(20)
	load("res://mobs/mob.gd").warm(c.kind)
	var b: Node = load("res://mobs/boss.gd").make("boss3" if c.kind == "boss3b" else c.kind)
	b.position = p.position + Vector2(c.gap, 0)
	main.room.add_child(b)
	main.room.alive.append(b)
	await wait(4)
	if c.kind == "boss3b":
		b.kind = "boss3b"
		b.lives = 0
		b._data = b._frames["boss3b"]
	b.hp = 100000.0
	for i in 200:
		b._wait = 99.0
		b.position.x = p.position.x + c.gap
		await wait(1)
		if b.mode == b.MOVE:
			break
	main._focus = p.position + Vector2(c.gap * c.at, -150)
	b._turn(-1)
	for i in 45:
		b._wait = 99.0
		b.velocity.x = 0.0
		b.position.x = p.position.x + c.gap
		await wait(1)
	main.camera.position = main._target()
	action()
	if c.move:
		b._begin(c.move)
	for i in 230 if c.has("push") else 170:
		for k: Array in c.keys:
			if i == k[0]:
				press(k[1], true)
			if i == k[0] + k[2]:
				press(k[1], false)
		if c.has("push"):
			b._wait = 99.0
			b.position.x = p.position.x + c.gap
			main._lens = 1.25 + 0.95 * ease(i / 200.0, -1.6)
			main._focus = p.position + Vector2(c.gap, -170)
			main.camera.position = main._target()
		game.hp = game.max_hp
		await wait(1)


func tale() -> void:
	main._scroll([[1, "옛날, 달도 마음 놓고 눈을 감던 마을이 있었다."], [2, "그러던 어느 밤, 하늘이 눈을 떴다."], [4, "살아남은 이들이 인형을 만들었다. 이름은, 니유."]])
	game.touch = true # 안내 글을 감춘다
	for n: Node in main.get_children():
		if n is CanvasLayer and n.get_child_count() and "_fingers" in n.get_child(0):
			n.visible = false
	Engine.time_scale = 1.45
	await wait(12)
	main._lids.set_shader_parameter("open", 1.0)
	action()
	var t: Node = main.tale
	for i in 3:
		while t._drawn[t.page] < 1.0 or t._wrote < t.pages[t.page][1].length() + 2:
			await wait(1)
		print("장 끝 ", Engine.get_process_frames())
		if i < 2:
			t.next()
	await wait(80)


func wake() -> void:
	main.hud.visible = false
	await wait(30)
	var w: Control = load("res://story/waking.gd").new()
	main._stage(w)
	w._t = 0.75
	w.pivot_offset = Vector2(960, 420)
	action()
	for i in 230:
		w.scale = Vector2.ONE * (1.0 + 0.55 * ease(i / 200.0, -1.8))
		await wait(1)


func title() -> void:
	main._scroll()
	game.touch = true
	for n: Node in main.get_children():
		if n is CanvasLayer and n.get_child_count() and "_fingers" in n.get_child(0):
			n.visible = false
	var t: Node = main.tale
	t.page = t.pages.size()
	t._at = float(t.page)
	await wait(12)
	main._lids.set_shader_parameter("open", 1.0)
	action()
	await wait(560)


func _physics_process(delta: float) -> bool:
	if acting:
		return false
	if game and game.main:
		game.main.hud.visible = false
		game.main._lens = keep_lens
	return super(delta)
