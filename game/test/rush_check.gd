extends SceneTree
## 돌진·창 3타·창 스킬의 거리와 걸린 시간, 길에 선 적이 받는 피해를 잰다. godot --headless --path game --fixed-fps 60 -s test/rush_check.gd [-- 강화=3]
const CASES := ["돌진", "창 3타", "창 스킬"]
var game: Node
var main: Node
var p: Node
var t := 0
var n := 0
var xs: Array[float] = []
var foes: Array = []
var with_foe := false

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "shop3"
	root.add_child(main)
	p = main.player
	for a in OS.get_cmdline_user_args():
		if a.begins_with("강화="):
			game.level = int(a.get_slice("=", 1))

func _physics_process(_d: float) -> bool:
	if p == null:
		return false
	t += 1
	if t == 30:
		game.weapon = "spear"
		p.place(Vector2(700, 16 * 64.0))
		p._face(1)
		p.dash_wait = 0.0
		game.skill_wait = 0.0
		xs.clear()
		if with_foe:
			for gap: float in [150.0, 450.0]:
				main.room.summon("basic", Vector2(700 + gap, 16 * 64.0))
				var m: Node = main.room.alive.back()
				m.hp = 100000.0
				foes.append(m)
	if t == 45:
		p.invincible = 0.0
		if n == 0:
			p._want.dash = 0.1
		elif n == 1:
			p._combo = 1
			p._combo_left = 1.0
			p._want.attack = 0.1
		else:
			p._want.skill = 0.1
	if t >= 45:
		p.invincible = maxf(p.invincible, 0.05)
		xs.append(p.position.x)
	if t == 150:
		var far := xs.back() - xs[0] as float
		var a := 0
		while a < xs.size() - 1 and xs[a] - xs[0] < 5.0:
			a += 1
		var b := a
		while b < xs.size() - 1 and xs[b] - xs[0] < far * 0.9:
			b += 1
		var top := 0.0
		for i in range(1, xs.size()):
			top = maxf(top, xs[i] - xs[i - 1])
		var line := "%s%s: 거리 %.0f, 90%%까지 %d프레임, 가장 빠를 때 초속 %.0f" % [CASES[n], " (적 있음)" if with_foe else "", far, b - a + 1, top * 60]
		for m: Node in foes:
			line += " · 피해 %.0f" % (100000.0 - m.hp)
			main.room.alive.erase(m)
			m.queue_free()
		print(line)
		foes.clear()
		t = 0
		n += 1
		if n == 3:
			if with_foe:
				return true
			with_foe = true
			n = 1
	return false
