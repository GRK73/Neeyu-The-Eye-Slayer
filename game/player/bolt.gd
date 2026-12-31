class_name Bolt
extends Node2D
## 니유가 날리는 것: 화살, 마법탄, 검기, 땅에서 솟는 기둥, 충격파.

var kind := "bolt"
var velocity := Vector2.ZERO
var gravity := 0.0
var homing := 0.0 ## 클수록 급하게 꺾어 적을 쫓는다
var damage := 9.0
var knock := Vector2(180, -90)
var pierce := 1 ## 몇 마리까지 맞히는가
var life := 1.2
var delay := 0.0 ## 이만큼 기다렸다가 나타난다
var size := 1.0
var box := Vector2(34, 30) ## 맞는 범위
var heavy := false
var hits_wall := true
var fade := 1.0 ## 멀리 갈수록 약해져 마지막에 남는 피해의 비율
var boom := 0.0 ## 부딪힌 자리에서 터지는 피해
var bounce := 0 ## 터지지 않고 튕기는 횟수
var back_at := 0.0 ## 이 시간이 지나면 니유에게 되돌아온다
var orbit := NAN ## 니유 둘레를 도는 자리(각도)
var split := 0 ## 터질 때 갈라져 나오는 작은 눈알 수
var _age := 0.0
var _seen := {}
var _art: Sprite2D
var _trail: PackedVector2Array = []

const TINT := {arrow = Color("fff3c8"), rain = Color("fff3c8"), bolt = Color("7fe4ff"), mote = Color("8ff5e8"), crescent = Color("9be8ff"), pillar = Color("ff7ac8"), shock = Color("ffc83a"), charged = Color("ffd23a"), blast = Color("8ff0ff"), pellet = Color("ffb84d"), ball = Color("ff6a5a"), punch = Color("ffe14a"), lance = Color("b9f0ff"), knife = Color("d9a8ff"), guard = Color("c9a0ff")}


static func fire(what: String, at: Vector2, vel: Vector2, set_up := {}) -> Bolt:
	var b := Bolt.new()
	b.kind = what
	b.position = at
	b.velocity = vel
	for key: String in set_up:
		b.set(key, set_up[key])
	Game.main.room.add_child(b)
	return b


func _ready() -> void:
	z_index = 7
	add_to_group("bolts")
	_art = Sprite2D.new()
	_art.texture = load("res://player/art/%s.png" % ("arrow" if kind in ["rain", "charged"] else "mote" if kind == "guard" else kind))
	_art.scale = Vector2.ONE * size
	if _grounded():
		_art.offset.y = -_art.texture.get_height() / 2.0
		_art.flip_h = velocity.x < 0
	if kind == "blast" or kind == "crescent" and Game.level > 0: # 휘두른 자국과 같은 빛깔로
		var dye := ShaderMaterial.new()
		dye.shader = preload("res://units/common/slash.gdshader")
		dye.set_shader_parameter("glow", Weapons.glow())
		dye.set_shader_parameter("amount", 1.0)
		dye.set_shader_parameter("rainbow", 1.0 if Game.level >= Weapons.MAX_LEVEL else 0.0)
		_art.material = dye
	add_child(_art)
	visible = delay <= 0.0


func _grounded() -> bool:
	return kind in ["pillar", "shock", "lance"]


func _physics_process(delta: float) -> void:
	if delay > 0.0:
		delay -= delta
		if delay > 0.0:
			return
		visible = true
		if kind in ["pillar", "lance"]:
			Game.main.fx.puff(position, 0.6)
			Game.sfx("cast" if kind == "pillar" else "stab", -9.0, 0.15)
		if kind == "blast":
			rotation = randf() * TAU
			Game.main.fx.puff(position + Vector2(0, 60), 0.7)
			Game.main.fx.burst(position, _tint(), 6)
			Game.sfx("boom" if size > 1.0 else "pop", -4.0, 0.15)
			Game.shake(0.8 if size > 1.0 else 0.3)
	_age += delta
	if homing > 0.0 and _age > 0.16:
		var foe := nearest(position, 900.0)
		if foe:
			var speed := move_toward(velocity.length(), 760.0, 900 * delta)
			velocity = velocity.normalized().slerp((foe.center() - position).normalized(), minf(homing * delta, 1.0)) * speed
	if back_at > 0.0 and _age > back_at: # 단검이 되돌아온다. 오는 길에 한 번 더 벤다
		var home := Game.main.player.center() - position
		if not _seen.has("back"):
			_seen.clear()
			_seen["back"] = true
		velocity = velocity.lerp(home.normalized() * 1500.0, minf(delta * 11.0, 1.0))
		if home.length() < 60.0:
			queue_free()
			return
	if not is_nan(orbit):
		orbit += 3.6 * delta
		position = Game.main.player.center() + Vector2.from_angle(orbit) * Vector2(135, 105) * minf(_age * 4.0, 1.0)
		if int(_age / 2.5) != int((_age - delta) / 2.5):
			_seen.clear()
		if life - _age < 0.5:
			modulate.a = (life - _age) * 2.0
	velocity.y += gravity * delta
	var next := position + velocity * delta
	if hits_wall and velocity != Vector2.ZERO:
		var lift := Vector2(0, -20) if _grounded() else Vector2.ZERO
		var wall := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(position + lift, next + lift + velocity.normalized() * 8, 1))
		if wall and bounce > 0:
			bounce -= 1
			_seen.clear()
			position = wall.position + wall.normal * 12
			velocity = velocity.bounce(wall.normal) * Vector2(0.95, 0.88)
			Game.main.fx.star(position, 0.7, _tint())
			Game.main.fx.puff(position, 0.9)
			Game.shake(0.35)
			Game.sfx("thump", -3.0)
			return
		if wall:
			position = wall.position - lift - velocity.normalized() * 10
			_end()
			return
	if kind == "shock" and _age > 0.04: # 땅이 끊기면 멈춘다
		if get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(next + Vector2(0, -20), next + Vector2(0, 30), 3)).is_empty():
			queue_free()
			return
	position = next
	if not _grounded() and kind != "blast":
		rotation = velocity.angle() if not kind in ["mote", "ball", "knife", "guard"] else rotation + signf(velocity.x + 0.01) * (7.0 if kind in ["mote", "guard"] else 26.0 if kind == "knife" else 11.0) * delta
		_trail.append(position)
		if _trail.size() > (9 if kind != "crescent" else 1):
			_trail.remove_at(0)
	_look()
	_touch()
	if _age > life:
		if kind in ["bolt", "mote", "arrow", "ball", "punch"]:
			_end()
		else:
			queue_free()
	queue_redraw()


func _look() -> void:
	var u := _age / life
	match kind:
		"pillar", "lance":
			_art.scale = Vector2(1 - 0.5 * u * u, sin(minf(u * 2.4, 1.0) * PI * 0.5) * (1 - maxf(0, u - 0.6) * 2.4)) * size
		"blast":
			_art.scale = Vector2.ONE * size * (0.45 + 0.75 * ease(u, 0.3))
			modulate.a = 1.0 - u * u
		"shock":
			_art.scale = Vector2(1, sin(minf(u * 6, 1.0) * PI * 0.5) * (1 - u * u) * randf_range(0.85, 1.1)) * size
		"crescent":
			_art.scale = Vector2(size * (0.7 + 0.5 * minf(u * 3, 1)), size * (0.8 + 0.5 * minf(u * 3, 1)))
			modulate.a = 1 - maxf(0, u - 0.7) * 3.3


## 강화한 무기로 쏜 것은 단계의 빛깔을 띤다
func _tint() -> Color:
	return Weapons.glow() if Game.level > 0 else TINT[kind]


func _rect() -> Rect2:
	var b := box * size
	return Rect2(position - (Vector2(b.x / 2, b.y) if _grounded() else b / 2), b)


func _touch() -> void:
	var r := _rect()
	for m: Mob in get_tree().get_nodes_in_group("mobs"):
		if _seen.has(m) or not m.can_be_hit() or not r.intersects(m.hurt_rect()):
			continue
		_seen[m] = true
		var d := 1.0 if velocity.x == 0 and m.position.x >= position.x or velocity.x > 0 else -1.0
		m.hit(damage * lerpf(1.0, fade, minf(_age / life, 1.0)) * Game.attack_rate() * randf_range(0.92, 1.08), Vector2(knock.x * d, knock.y), heavy)
		Game.hitstop(0.05 if heavy else 0.025)
		Game.shake(0.3 if heavy else 0.14)
		pierce -= 1
		if pierce <= 0:
			_end()
			return
	for s: Shot in get_tree().get_nodes_in_group("shots"):
		if s.can_cut and r.grow(6).has_point(s.position):
			s.pop()


func _end() -> void:
	if boom > 0.0: # 눈알 포탄
		fire("blast", position, Vector2.ZERO, {damage = boom, knock = Vector2(320, -420), pierce = 99, life = 0.34, size = 1.35 if split > 0 or size > 0.7 else 0.62, box = Vector2(200, 210), delay = 0.001, heavy = true, hits_wall = false})
		for i in split:
			fire("ball", position + Vector2(0, -14), Vector2((i - (split - 1) / 2.0) * 210 + randf_range(-30, 30), randf_range(-760, -600)), {damage = 4.0, gravity = 2100.0, size = 0.4, box = Vector2(110, 110), life = 1.3, boom = 11.0})
	if kind == "punch":
		Game.main.fx.star(position, 0.9, _tint())
	Game.main.fx.burst(position, _tint(), 7 if kind != "arrow" else 3)
	if kind in ["bolt", "mote", "pellet"]:
		Game.main.fx.star(position, 0.35, _tint())
	queue_free()


static func nearest(from: Vector2, reach: float) -> Mob:
	var best: Mob = null
	var gap := reach
	for m: Mob in Game.main.get_tree().get_nodes_in_group("mobs"):
		var d := m.center().distance_to(from)
		if d < gap and m.can_be_hit():
			gap = d
			best = m
	return best


func _draw() -> void:
	if _trail.size() < 2:
		return
	draw_set_transform_matrix(get_transform().affine_inverse())
	for i in _trail.size() - 1:
		var u := float(i + 1) / _trail.size()
		draw_line(_trail[i], _trail[i + 1], Color(_tint(), 0.55 * u), (5 + Game.level if kind in ["arrow", "rain"] else 10 if kind == "pellet" else 17) * u * size)
	draw_set_transform_matrix(Transform2D.IDENTITY)
