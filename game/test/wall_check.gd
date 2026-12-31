extends SceneTree
## 벽 너머의 니유를 쫓는 몹이 벽 앞에서 떨지 않고 서 있는지 잰다. godot --headless --path game --fixed-fps 60 -s test/wall_check.gd
var main: Node
var bad := 0

func _initialize() -> void:
	await process_frame
	var game := root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "shop3"
	root.add_child(main)
	var p: Node = main.player
	for i in 40:
		await physics_frame
	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	var c := CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = Vector2(64, 260)
	wall.add_child(c)
	wall.position = Vector2(1100, 1024 - 130)
	main.room.add_child(wall)
	for side: int in [-1, 1]:
		for q: Array in [["basic", 1], ["worm", 1], ["horn", 1], ["guard", 1], ["bomb", 1], ["bite", 1], ["basic", 3], ["guard", 3], ["boss1", 1], ["boss2", 1], ["boss3", 1]]:
			await one(p, game, q[0], q[1], side)
	print("벽 앞 확인: 잘못 %d" % bad)
	quit()

func one(p: Node, game: Node, kind: String, count: int, side: int) -> void:
	for m: Node in main.room.alive.duplicate():
		main.room.alive.erase(m)
		m.queue_free()
	await physics_frame
	p.place(Vector2(1100 - side * 420, 1024)) # 벽 너머, 공격하지 않을 만큼 멀리
	for i in count:
		if kind.begins_with("boss"):
			var b: Node = load("res://mobs/boss.gd").make(kind)
			b.kind = kind
			b.position = Vector2(1100 + side * 190, 1024)
			main.room.add_child(b)
			main.room.alive.append(b)
		else:
			main.room.summon(kind, Vector2(1100 + side * (170 + i * 70), 1024))
			main.room.alive.back().calm = true
	var list: Array = main.room.alive.duplicate()
	var turns := 0
	var flips := 0
	var walked := 0
	var span := 0.0
	var last := {}
	for i in 300:
		for m: Node in list:
			m._wait = 9.0
		p.invincible = 1.0
		await physics_frame
		if i < 150: # 벽까지 걸어가는 시간
			continue
		for m: Node in list:
			var art: float = m._art.region_rect.position.x + m._art.region_rect.position.y * 10000
			var stand: bool = absf(m.velocity.x) < 12
			if last.has(m):
				var l: Array = last[m]
				var d: float = m.position.x - l[0]
				if absf(d) > 0.05:
					if l[1] and signf(d) != l[1]:
						turns += 1
					l[1] = signf(d)
				flips += int(stand != l[2])
				walked += int(not stand)
				l[0] = m.position.x
				l[2] = stand
				span = maxf(span, absf(m.position.x - l[3]))
			else:
				last[m] = [m.position.x, 0.0, stand, m.position.x]
	var ok := turns <= 2 * count and flips <= 2 * count
	bad += int(not ok)
	print("%s ×%d %s: 방향 바뀜 %d, 걷기↔서기 %d, 움직인 폭 %.1f, 걸은 프레임 %d %s" % [kind, count, "왼쪽 벽" if side > 0 else "오른쪽 벽", turns, flips, span, walked, "됨" if ok else "떪"])
