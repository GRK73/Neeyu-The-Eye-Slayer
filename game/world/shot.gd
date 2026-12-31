class_name Shot
extends Node2D
## 몹이 쏘는 것: 마법탄·눈물·씨눈·충격파. 칼로 베면 터진다(충격파는 빼고).
## surge는 보스가 내려찍을 때 땅을 타고 퍼지는 큰 충격파다. 그림 없이 그리고, radius가 높이다

var kind := "orb"
var velocity := Vector2.ZERO
var gravity := 0.0
var homing := 0.0
var radius := 16.0
var damage := 8.0
var life := 4.0
var size := 0.4
var spin := 0.0
var can_cut := true
var by: Mob ## 쏜 몹
var harmless := false ## 보이기만 하고 아프지 않다
var loop := 0.0 ## 이만큼 뒤에 던진 자리로 돌아온다(도끼)
var _first := Vector2.ZERO
var back := false ## 권갑에 튕겨나 쏜 쪽으로 돌아가는 중
var _age := 0.0


static func fire(shot_kind: String, at: Vector2, vel: Vector2, set_up := {}) -> Shot:
	var s := Shot.new()
	s.kind = shot_kind
	s.position = at
	s.velocity = vel
	for key: String in set_up:
		s.set(key, set_up[key])
	Game.main.room.add_child(s)
	return s


func _ready() -> void:
	add_to_group("shots")
	z_index = 6
	if kind != "surge":
		var art := Sprite2D.new()
		art.texture = load("res://mobs/art/shot_%s.png" % kind)
		art.scale = Vector2.ONE * size
		add_child(art)
	_first = velocity
	if kind in ["arrow", "kunai", "wave"]:
		rotation = velocity.angle()


func _physics_process(delta: float) -> void:
	_age += delta
	var player := Game.main.player
	if homing > 0.0 and _age < 1.2:
		velocity = velocity.lerp((player.center() - position).normalized() * velocity.length(), homing * delta)
	velocity.y += gravity * delta
	if loop > 0.0 and not back:
		velocity = _first * cos(PI * _age / loop)
		if _age >= loop:
			queue_free()
			return
	var next := position + velocity * delta
	if kind == "tear":
		rotation = velocity.angle() + PI / 2 + PI
	elif kind == "arrow" and gravity > 0.0:
		rotation = velocity.angle()
	rotation += spin * delta
	if kind not in ["spike", "surge", "fall", "wave", "axe"] or kind == "fall" and _age > 0.25 or back and kind not in ["spike", "surge"]:
		var q := PhysicsRayQueryParameters2D.create(position, next, 3 if velocity.y > 0 and gravity > 0 else 1)
		var wall := get_world_2d().direct_space_state.intersect_ray(q)
		if wall:
			if kind == "tear" and not back and wall.normal.y < -0.5:
				Puddle.make(wall.position)
			if kind == "fall":
				Game.main.fx.puff(wall.position, 0.8)
				Game.shake(0.18)
			pop()
			return
	elif kind == "spike":
		var u := _age / life
		scale = Vector2(1, sin(minf(u * 1.4, 1.0) * PI * 0.5) * (1.0 - u * u))
	position = next
	if kind == "surge":
		queue_redraw()
		if int(_age * 60) % 5 == 0:
			Game.main.fx.puff(position - Vector2(signf(velocity.x) * 50, 0), 0.4)
		if position.x < 60 or position.x > Game.main.room.width() - 60:
			queue_free()
			return
	if back:
		for m: Mob in get_tree().get_nodes_in_group("mobs"):
			var q := m.hurt_rect()
			if m.can_be_hit() and (reach().intersects(q) if kind == "surge" else position.distance_to(position.clamp(q.position, q.end)) < radius + 14):
				m.hit(24.0 * Game.attack_rate(), Vector2(signf(velocity.x) * 280, -240), true)
				Game.hitstop(0.06)
				pop()
				return
		if _age > life:
			queue_free()
		return
	if harmless:
		if _age > life:
			queue_free()
		return
	var r := player.hurt_rect()
	if reach().intersects(r) if kind == "surge" else position.distance_to(position.clamp(r.position, r.end)) < radius:
		if player.hurt(damage, position.x, self) and kind not in ["spike", "surge", "wave", "axe"] and not back:
			pop()
			return
	if _age > life:
		queue_free()


## 앞으로 말리는 파도의 겉모양. 높이 1
const CREST := [Vector2(-84, 0), Vector2(-60, -0.1), Vector2(-38, -0.28), Vector2(-22, -0.52), Vector2(-10, -0.78), Vector2(4, -0.95), Vector2(22, -1.0), Vector2(42, -0.95), Vector2(56, -0.82), Vector2(62, -0.64), Vector2(50, -0.72), Vector2(38, -0.7), Vector2(29, -0.58), Vector2(27, -0.42), Vector2(33, -0.25), Vector2(46, -0.1), Vector2(66, 0)]


## 큰 충격파의 지금 높이. 솟았다가 끝에서 가라앉는다
func _tall() -> float:
	return radius * (1.0 + 0.04 * sin(_age * 22)) * ease(clampf(_age / 0.1, 0, 1), 0.5) * (1.0 - smoothstep(life - 0.22, life, _age))


## 큰 충격파가 아픈 자리. 보이는 것보다 조금 작다
func reach() -> Rect2:
	var h := _tall() * 0.75
	return Rect2(position + Vector2(-36, -h), Vector2(72, h))


func _draw() -> void:
	if kind != "surge":
		return
	var h := _tall()
	if h < 8.0:
		return
	var d := signf(velocity.x)
	for i in 5: # 어두운 숲에서도 보이게 뒤에서 빛난다
		draw_circle(Vector2(0, -h * 0.45), h * (0.95 - 0.13 * i), Color(1.0, 0.55, 0.2, 0.07))
	for i in 3: # 뒤에 끌리는 흙먼지
		draw_circle(Vector2(-d * (74 + i * 26), -12 + 3 * i), (22 - 5 * i) * (1 + 0.15 * sin(_age * 25 + i * 2)), Color(1.0, 0.85, 0.65, 0.4 - 0.1 * i))
	var curl := CREST.map(func(p: Vector2) -> Vector2: return Vector2(d * (p.x + 5 * sin(_age * 28) * -p.y), p.y * h))
	var edge := PackedVector2Array(curl)
	edge.append(curl[0])
	draw_polyline(edge, Fx.LINE, 15.0, true)
	for layer: Array in [[1.0, Color("f0601a")], [0.8, Color("ffa62e")], [0.58, Color("ffe066")], [0.32, Color("fffbe6")]]:
		draw_colored_polygon(PackedVector2Array(curl.map(func(p: Vector2) -> Vector2: return Vector2(-d * 6 * (1 - layer[0]), 0) + p * layer[0])), layer[1])
	for i in 5: # 튀어 오르는 돌
		var u := fposmod(_age * 2.6 + i * 0.21, 1.0)
		var at := Vector2(d * (-56 + 28 * i - 40 * u), -h * 0.5 - (50 + 14 * (i % 3)) * sin(PI * u))
		var s := (9.0 - i % 3 * 2) * (1.0 - 0.5 * u)
		var turn := _age * 9 + i
		for ring: Array in [[s + 4, Fx.LINE], [s, Color("b98a5a")]]:
			var stone: PackedVector2Array = []
			for j in 5:
				stone.append(at + Vector2.from_angle(turn + j * TAU / 5) * ring[0])
			draw_colored_polygon(stone, ring[1])


func thrower() -> Mob:
	return by if is_instance_valid(by) else null


## 튕겨나서 foe에게 곧장 되돌아간다. foe가 없으면 side 쪽으로
func turn_back(foe: Mob, side: int) -> void:
	back = true
	can_cut = false
	homing = 0.0
	gravity = 0.0
	_age = 0.0
	life = 1.2
	spin *= 3.0
	var toward := (foe.center() - position).normalized() if foe and kind not in ["spike", "surge"] else Vector2(side, 0)
	velocity = toward * (850.0 if kind in ["spike", "surge"] else 1350.0)
	modulate = Color(1.5, 1.35, 0.6)


func pop() -> void:
	Game.main.fx.burst(position, {orb = Color("ff7ac8"), tear = Color("8fe6ff"), seed = Color("ffffff"), fall = Color("ff8a3a"), arrow = Color("ffe9a0"), kunai = Color("ffc0dc"), axe = Color("ff9a8a"), wave = Color("8fb4ff")}.get(kind, Color.WHITE), 5)
	Game.sfx("pop", -12.0)
	queue_free()


## 눈물 웅덩이: 잠시 남아 밟으면 아프다
class Puddle:
	extends Node2D
	var _age := 0.0

	static func make(at: Vector2) -> void:
		var p := Puddle.new()
		p.position = at
		Game.main.room.add_child(p)

	func _ready() -> void:
		z_index = 3
		var art := Sprite2D.new()
		art.texture = load("res://mobs/art/shot_puddle.png")
		add_child(art)

	func _physics_process(delta: float) -> void:
		_age += delta
		scale = Vector2.ONE * minf(_age * 6, 1.0) * clampf((3.2 - _age) * 3, 0.0, 1.0)
		if _age > 3.2:
			queue_free()
		elif Game.main.player.hurt_rect().grow(-4).intersects(Rect2(position + Vector2(-24, -6), Vector2(48, 10))):
			Game.main.player.hurt(5, position.x + randf_range(-1, 1))
