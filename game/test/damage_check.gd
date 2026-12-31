extends SceneTree
## 무기의 실제 피해를 잰다. godot --headless --path game --fixed-fps 60 -s test/damage_check.gd -- 무기=sword [강화=0] [초=12]
## 크고 밀리지 않는 적 하나(와 셋)를 알맞은 거리에서 쉬지 않고 때렸을 때의 1초 피해, 스킬과 교체 스킬 한 번의 피해를 적는다.
const FAR := {sword = 100.0, spear = 165.0, hammer = 115.0, staff = 330.0, bow = 430.0, gun = 150.0, glove = 75.0, dagger = 85.0}
var game: Node
var main: Node
var p: Node
var opt := {}
var sum := 0.0
var sums := {}
var _before := 0.0
var _was := &""
var FLOOR := 16 * 64.0

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	await process_frame
	seed(7)
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "shop1"
	root.add_child(main)
	p = main.player
	game.damaged.connect(func(m: Node, d: float) -> void:
		sum += d
		sums[m] = sums.get(m, 0.0) + d)
	await wait(50)
	var W: Dictionary = load("res://player/weapons.gd").DATA
	var seconds := float(opt.get("초", "12"))
	for id: String in String(opt["무기"]).split("+"):
		var one := await basic(id, 1, seconds)
		var three := await basic(id, 3, seconds)
		var hold := await basic(id, 1, seconds, true) if W[id].has("charge") else 0.0
		var skill := await special(id, "skill")
		var swap := await special(id, "swap")
		var far := await basic(id, 1, 6.0, false, 600.0)
		print("%-7s %d강 · 기본 %3.0f/초%s · 셋 %3.0f/초 · 600 떨어져 %3.0f/초 · 스킬 %3.0f(%.0f초마다) · 교체 %3.0f · 모두 합쳐 %3.0f/초" % [id, int(opt.get("강화", "0")), one, " (당겨 쏘기 %.0f)" % hold if hold else "", three, far, skill, W[id].cool, swap, maxf(one, hold) + skill / W[id].cool + swap / 8.0])
	quit()

func wait(n: int) -> void:
	for i in n:
		await physics_frame

func press(action: String, down: bool) -> void:
	if down:
		Input.action_press(action)
	else:
		Input.action_release(action)
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)

func foe(x: float) -> Node:
	main.room.summon("bite", Vector2(x, FLOOR))
	var m: Node = main.room.alive.back()
	m.hp = 1e7
	m.calm = true
	m.info.speed = 0.001
	m.set_meta("x", x)
	return m

func ready(id: String, n: int, far: float) -> void:
	for m: Node in main.room.alive.duplicate():
		main.room.alive.erase(m)
		m.queue_free()
	for b: Node in get_nodes_in_group("bolts"):
		b.queue_free()
	await wait(3)
	for i in n:
		foe(1500 + i * 70)
	game.hand = 0
	game.bag = [{id = id, level = int(opt.get("강화", "0")), wait = 0.0}, {id = "sword" if id != "sword" else "spear", level = 0, wait = 0.0}]
	p.equip(id)
	p.place(Vector2(1500 - far, FLOOR))
	p._face(1)
	await wait(40)
	sum = 0.0

func hold_still(far: float) -> void:
	for m: Node in main.room.alive:
		m.position.x = m.get_meta("x")
		m.facing = -1
	var began: bool = p.state == p.ATTACK and (p.rig.time() < _before or p.rig.current != _was) # 새 동작을 시작했다. 사람이라면 다시 거리를 맞춘다
	_before = p.rig.time()
	_was = p.rig.current
	if (p.state == p.MOVE or began and _was != &"swap" and _was != &"skill") and p.is_on_floor():
		if absf(p.position.x - (1500 - far)) > 45:
			p.position.x = 1500 - far
		p._face(1)

func basic(id: String, n: int, seconds: float, hold := false, far := 0.0) -> float:
	far = far if far else FAR[id]
	await ready(id, n, far)
	for i in int(seconds * 60):
		if hold:
			press("attack", p.charge_rate() < 1.0)
		elif i % 6 == 0:
			press("attack", true)
		elif i % 6 == 3:
			press("attack", false)
		hold_still(far)
		await wait(1)
	press("attack", false)
	return sum / seconds

func special(id: String, what: String) -> float:
	var total := 0.0
	for k in 3:
		var far: float = 120.0 if id == "staff" and what == "swap" else FAR[id] # 결계는 붙어야 맞는다
		await ready(id, 1, far)
		game.skill_wait = 0.0
		game.swap_wait = 0.0
		if what == "swap": # 다른 무기를 들고 있다가 바꿔 든다
			game.hand = 1
			p.equip(game.weapon)
		press(what, true)
		await wait(2)
		press(what, false)
		for i in 330:
			hold_still(far)
			await wait(1)
		total += sum
	return total / 3.0
