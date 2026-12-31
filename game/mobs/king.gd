class_name King
extends Boss
## 3장 보스 마왕. 소환물과 문지기의 공격을 섞어 쓰고 자기만의 공격 셋(눈빛 쓸기, 눈동자 고리, 지팡이 찍기)이 있다.
## 한 번 쓰러뜨리면 본모습으로 다시 일어난다.

const MOVES := {
	gaze = {anim = 1, pace = 0.78, wind = [[0.0, 0.95, 0.68], [1.82, 2.4, 1.3]], omen = [["area", 0.05, 0.95, Rect2(70, -62, 1100, 62)], ["rays", 0.05, 0.95]], w = 1.2}, # 눈빛 쓸기
	rings = {anim = 2, wind = [[0.0, 0.5, 0.58]], omen = [["ring", 0.02, 0.5, Vector2(95, -235), 80.0], ["rays", 0.02, 0.5]], w = 1.1}, # 눈동자 고리
	stomp = {anim = 3, wind = [[0.0, 0.6, 0.64]], omen = [["area", 0.02, 0.6, Rect2(-60, -160, 220, 160)], ["waves", 0.02, 0.64]], w = 1.2, harder = 1}, # 지팡이 찍기와 떨어지는 눈
	leap = {anim = 3, pace = 0.6, omen = [["land", -0.35, 0.58, 135.0, 210.0]], far = [200, 9999], w = 0.9, leap = [0.12, 0.64, 260], again = [0, 1]}, # 소환물에게서
	step = {anim = 4, pace = 0.55, w = 1.0, again = [0, 1]}, # 문지기에게서: 사라졌다가 꿰뚫기
	grid = {anim = 5, pace = 0.76, hold = [1.2, 2.6], ult = "모든 눈이 뜬다"}, # 빛 기둥이 번갈아 내리꽂힌다
}
## 본모습에서만
const MORE := {
	watch = {anim = 5, pace = 0.7, w = 1.0}, # 안전한 자리
	bars = {anim = 3, pace = 0.76, w = 1.0, hold = [1.0, 0.7]}, # 창살
	dark = {anim = 5, pace = 0.76, hold = [1.2, 4.2], ult = "감긴 세상"}, # 어둠 속에서 빛을 따라간다
}
const EYE := Vector2(0, -145)
const LOW := 1.05 ## 레이저가 처음 닿는 발치의 각도
const SWEEP := [1.12, 1.76] ## 레이저가 훑는 시간


func _ready() -> void:
	lives = 1
	super()
	Mob.warm("boss3b")


func _moves() -> Dictionary:
	return MOVES if lives > 0 else MOVES.merged(MORE)


func _rays() -> Array:
	if move == "gaze":
		return [[EYE, Vector2(cos(_angle) * facing, sin(_angle)), _beam_length]]
	var n := 10 if lives == 0 else 8
	return range(n).map(func(i: int) -> Array: return [Vector2(facing * 95, -235), Vector2.from_angle(TAU * i / n), 340.0]) if move == "rings" else []


func _eyes() -> int:
	return 40


func _coins() -> int:
	return 30


## 첫 번째로 쓰러지면 본모습을 드러낸다
func _die(knock: Vector2) -> void:
	if lives <= 0:
		if Game.hard and not Game.saved.ended and Game.hp > 0:
			_fall()
		else:
			super(knock)
		return
	lives -= 1
	Danger.clear()
	_marks.clear()
	for s: Shot in get_tree().get_nodes_in_group("shots"):
		s.queue_free()
	hp = info.hp
	rage = false
	info = _info().duplicate()
	info.hp *= _tough()
	info.color = "ff2a4a"
	info.wait *= 0.8
	info.speed *= 1.15
	kind = "boss3b"
	_data = _frames[kind]
	mode = SPAWN
	time = 0.0
	rest = 0.0
	tired = false
	weak = 1.0
	_spent = 0
	invulnerable = 2.0
	_wait = 1.0
	_ult_wait = 6.0
	velocity = Vector2.ZERO
	var fx := Game.main.fx
	for i in 4:
		fx.boom(center() + Vector2(randf_range(-110, 110), randf_range(-90, 90)))
	fx.shock(center(), 3.0)
	fx.star(center(), 3.0, Color("ff3a5a"))
	fx.say(center() + Vector2(0, -190), "진짜 눈을 떴다!", Color("ff5a6a"))
	Game.sfx("roar", 3.0, 0.0, 0.7)
	Game.shake(1.0)
	Game.slow(0.7, 0.3)
	var p := Game.main.player # 너무 붙어 있으면 밀려난다
	p.velocity = Vector2(signf(p.position.x - position.x) * 700, -350)


## 실전에서 처음 쓰러졌다: 터지지 않고 그 자리에서 눈을 감는다(main.gd의 ending)
func _fall() -> void:
	mode = DEAD
	hp = 0.0
	rest = 0.0
	velocity = Vector2.ZERO
	_beam = 0.0
	_marks.clear()
	remove_from_group("mobs")
	Danger.clear()
	for s: Shot in get_tree().get_nodes_in_group("shots"):
		s.queue_free()
	for m: Mob in get_tree().get_nodes_in_group("mobs"):
		m._die(Vector2.ZERO)
	Game.kills += 1
	Game.main.ending(self)


## 빛이 되어 흩어지고 왕관만 남는다
func fade_away() -> void:
	var fx := Game.main.fx
	var crown := Crown.new()
	crown.position = position + Vector2(0, -250)
	crown.floor_y = position.y
	get_parent().add_child(crown)
	create_tween().tween_property(_art, "modulate", Color(2.4, 2.0, 1.4, 0.0), 1.8).set_trans(Tween.TRANS_SINE)
	for i in 60:
		if not is_inside_tree():
			return
		fx.twinkle(center() + Vector2(randf_range(-110, 110), randf_range(-120, 120)), Color("ffe9a0") if i % 3 else Color.WHITE, randf_range(1.0, 2.4), Vector2(randf_range(-40, 40), randf_range(-260, -90)))
		await get_tree().create_timer(0.03).timeout
	visible = false


var invulnerable := 0.0


func can_be_hit() -> bool:
	return invulnerable <= 0.0 and super()


func _info() -> Dictionary:
	return BOSSES.boss3.merged({armor = true})


func _physics_process(delta: float) -> void:
	invulnerable -= delta
	super(delta)


func _act(to: Vector2, delta: float) -> void:
	var second := lives == 0
	match move:
		"gaze": # 땅에서 위로 훑어 올린다. 뛰어넘거나 돌진으로 지나간다
			if time < 0.6:
				_turn(to.x)
			if _once("charge", 0.1):
				Game.sfx("charge", -4.0)
			if _once("fire", 0.95):
				Game.sfx("laser", 0.0)
			# 발치를 잠깐 태우다가 한 번에 훑는다. 고르고 빠르게 지나가야 돌진 한 번(무적 0.25초)으로 뚫리고, 수평에서 바로 꺼져야 점프로 넘는다
			_beam = smoothstep(0.92, 0.99, time) * (1.0 - smoothstep(SWEEP[1], SWEEP[1] + 0.06, time))
			_angle = lerpf(LOW, 0.0, clampf(inverse_lerp(SWEEP[0], SWEEP[1], time), 0, 1))
			var from := position + EYE
			var ray := Vector2(cos(_angle) * facing, sin(_angle))
			var hit_at := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + ray * 1900, 1))
			_beam_length = from.distance_to(hit_at.position) if hit_at else 1900.0
			if _beam > 0.5:
				Game.shake(0.22)
				var p := Game.main.player
				var near_at := Geometry2D.get_closest_point_to_segment(p.center(), from, from + ray * _beam_length)
				if p.hurt_rect().grow(13).has_point(near_at) and not _done.has("parried"):
					if p.state == p.DASH and not p._info().has("parry"): # 돌진으로 스치면 이번 레이저는 뚫고 지나간 것이다
						_done["parried"] = true
					else:
						p.hurt(info.dmg, position.x, self)
				if hit_at:
					Game.main.fx.burst(hit_at.position, Color("9ffbff"), 1, Vector2(0, -0.7))
			if (second or rage) and _once("rain", 1.1):
				_drop("fall", 4)
		"rings":
			_turn(to.x)
			for w in 4 if rage else 3:
				if _once("ring%d" % w, 0.5 + w * 0.36):
					Game.sfx("cast", -3.0)
					var from := position + Vector2(facing * 95, -235)
					var n := 10 if second else 8
					for i in n:
						Shot.fire("orb", from, Vector2.from_angle(TAU * (i + 0.5 * (w % 2)) / n) * 250, {by = self, damage = info.dmg * 0.7, size = 0.5, spin = 3.0, life = 3.0, homing = 0.9 if i % 4 == 0 else 0.0})
		"stomp":
			if time < 0.38:
				_turn(to.x)
			if _once("stomp", 0.64):
				_slam(0.7)
				_shock(2, 460)
				_drop("fall", 9 if second else 6)
			if time >= 0.6 and time < 0.8:
				_touch(Rect2(-60, -160, 220, 160))
			if _again and time > 1.5:
				_repeat(0.1)
		"leap":
			if time < 0.12:
				_goal = clampf(Game.main.player.position.x, 220, Game.main.room.width() - 220)
				_turn(to.x)
			elif time < 0.64:
				if _once("jump", 0.12):
					Game.sfx("jump", 0.0)
					_done["speed"] = clampf((_goal - position.x) / 0.52, -1250, 1250) * pace()
				velocity.x = _done.speed
			if _once("land", 0.64):
				velocity.x = 0
				_slam(1.0)
				_shock(3, 500)
			if time >= 0.58 and time < 0.76:
				_touch(Rect2(-130, -200, 260, 200), "landed", 1.2)
			if _again and time > 1.05:
				_repeat(-0.35)
		"step":
			if _once("go", 0.0):
				Portal.open(Vector2(position.x, _ground.y), Color(info.color), 0.5)
				_teleport(_beside(randf_range(430, 560)))
				Portal.open(Vector2(position.x, _ground.y), Color(info.color), 0.95)
				_goal = Keeper.pierce(self, 0.42)
				_done["parried"] = true
			if time >= 0.42 and time < 0.52:
				if _once("dash", 0.42):
					Game.sfx("dash", 0.0)
					Keeper.lunge(self, _goal)
				position.x = lerpf(position.x, _goal, 0.5)
			if _again and time > 0.72:
				_repeat(0.0)
		"watch":
			if _once("light", 0.4):
				Flood.start({style = "keys", spots = Flood.pick(2, 170.0), wide = 170.0, wait = 1.2, live = 0.5, damage = info.dmg * 1.35, by = self, color = Color("ff5a7a")})
		"bars":
			for i in 3 if Game.hard else 2:
				if _once("drop%d" % i, 0.6 + i * 0.95):
					Game.shake(0.3)
					Keeper.bars(self, i + randi() % 2, 0.78)
		"grid":
			for w in 4 if Game.hard or second else 3:
				if _once("eye%d" % w, 0.45 + w * 0.92):
					var x := 60.0 + (125.0 if w % 2 else 0.0)
					var first := true
					while x < Game.main.room.width():
						if x > 130:
							Danger.column(x, _ground.y, 1000, {wide = 122.0, wait = 0.72, live = 0.24, damage = info.dmg * 1.6, by = self, style = "light", color = Color("ff5a7a") if second else Color("ffc83a"), sound = "laser" if first else "", silent = not first})
							first = false
						x += 250
		"dark":
			for i in 2:
				if _once("dark%d" % i, 0.5 + i * 2.95):
					Flood.start({style = "dark", spots = Flood.pick(2 if i else 1, 200.0, 400.0), wide = 200.0, wait = 1.35, live = 1.3, drift = 170.0 * [-1.0, 1.0].pick_random() if i == 0 else 0.0, damage = info.dmg * 1.7, by = self, color = Color("8a1040")})


func _draw() -> void:
	super()
	if mode != ATTACK or move != "gaze":
		return
	var to := EYE + Vector2(cos(_angle) * facing, sin(_angle)) * _beam_length
	if time < 0.95: # 땅에서 위로 훑고 지나갈 자리
		var u := clampf(time / 0.95, 0, 1)
		for i in 5:
			var way := _angle * (1.0 - (i + fposmod(_clock * 1.6, 1.0)) / 5.0)
			var at := EYE + Vector2(cos(way) * facing, sin(way)) * 260
			var side := Vector2(sin(way) * facing, -cos(way))
			var out := Vector2(cos(way) * facing, sin(way))
			if at.y > -16:
				continue
			draw_polyline(PackedVector2Array([at - out * 22 - side * 14, at, at + out * 22 - side * 14]), Color(1, 0.6, 0.5, u * (0.9 - 0.12 * i)), 8)
	elif _beam > 0.0:
		var w := _beam * (1 + 0.12 * sin(time * 60)) * 1.5
		for layer: Array in [[36, Color(0, 0.9, 1, 0.3)], [25, Color("3b0014")], [20, Color("19d9ea")], [11, Color("d8fffb")], [5, Color.WHITE]]:
			draw_line(EYE, to, layer[1], layer[0] * w)
