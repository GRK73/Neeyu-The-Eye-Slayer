class_name Captain
extends Boss
## 군단장 다섯. 저마다 보통 공격 넷과 필살기 하나를 쓴다. 뛰거나 돌진하거나 자리를 옮기면 모두 넘길 수 있다.
## 실전(하드)에서는 저마다 두 가지 공격이 더 세진다(harder와 Game.hard).

const MOVES := {
	knight = {
		charge = {anim = 1, wind = [[0.0, 0.5, 0.52]], omen = [["area", 0.02, 0.5, Rect2(-40, -140, 720, 140)]], far = [230, 9999], w = 1.2, harder = 1}, # 방패 돌진
		combo = {anim = 2, pace = 0.7, wind = [[0.0, 0.45, 0.48]], omen = [["area", 0.02, 0.45, Rect2(-10, -150, 215, 150)], ["area", 0.5, 0.87, Rect2(-10, -190, 215, 190)], ["area", 0.92, 1.34, Rect2(-10, -190, 260, 190)]], far = [0, 270], w = 1.6}, # 3단 베기
		guard = {anim = 3, wind = [[1.0, 1.45, 0.52]], omen = [["area", 1.0, 1.45, Rect2(0, -135, 340, 100)]], far = [0, 420], w = 1.0}, # 막고 되찌르기. 뒤에서 때리면 뚫린다
		wave = {anim = 4, pace = 0.8, wind = [[0.0, 0.56, 0.6]], omen = [["area", 0.02, 0.56, Rect2(60, -84, 1500, 76)], ["area", 0.88, 1.42, Rect2(60, -222, 1500, 80)], ["area", 1.5, 2.05, Rect2(60, -84, 1500, 76), "hard"]], far = [200, 9999], w = 1.2, hold = [0.85, 0.3]}, # 낮은 검기, 높은 검기
		quake = {anim = 5, pace = 0.74, hold = [0, 1.8], beat = [1.24, 1.24, 0.88, 3, 0.3, 0.25], leap = [0.78, 1.24, 170], ult = "대지 강타"}},
	archer = {
		aim = {anim = 1, pace = 0.6, omen = [["rays", 0.05, 0.74], ["rays", 0.8, 1.14], ["rays", 1.2, 1.54]], w = 1.2}, # 조준 사격 세 번
		fan = {anim = 2, wind = [[0.15, 0.72, 0.62]], omen = [["rays", 0.15, 0.72]], far = [180, 9999], w = 1.0}, # 부채꼴
		roll = {anim = 3, wind = [[0.0, 0.32, 0.5]], omen = [["rays", 0.02, 0.66]], far = [0, 260], w = 2.0, leap = [0.32, 1.0, 120]}, # 물러나며 쏘기
		rain = {anim = 4, far = [220, 9999], w = 1.0}, # 화살비
		storm = {anim = 5, pace = 0.68, hold = [0, 4.6], beat = [0.88, 1.12, 0.86, 6, 0.3, 0.2], ult = "꿰뚫는 시선"}},
	warrior = {
		chop = {anim = 1, wind = [[0.0, 0.72, 0.7]], omen = [["area", 0.05, 0.72, Rect2(-10, -210, 285, 210)]], far = [0, 300], w = 1.6}, # 내려찍기
		spin = {anim = 2, wind = [[0.0, 0.5, 0.54]], omen = [["area", 0.02, 0.5, Rect2(-165, -130, 330, 130)]], far = [0, 520], w = 1.0}, # 회전 도끼. 끝나면 어지러워한다
		throw = {anim = 3, wind = [[0.0, 0.55, 0.6]], omen = [["area", 0.02, 0.55, Rect2(60, -98, 720, 72)], ["area", 0.02, 0.55, Rect2(60, -248, 720, 72), "hard"]], far = [260, 9999], w = 1.2}, # 돌아오는 도끼
		leap = {anim = 4, pace = 0.72, omen = [["land", 0.05, 1.0, 125.0, 170.0]], far = [220, 9999], w = 1.0, leap = [0.5, 1.04, 210], harder = 1},
		split = {anim = 5, pace = 0.78, hold = [0, 1.6], beat = [1.7, 1.05, 0.88, 4, 0.32, 0.3], ult = "대지 가르기"}},
	mage = {
		orbs = {anim = 1, wind = [[0.0, 0.6, 0.66]], omen = [["ring", 0.05, 0.6, Vector2(80, -170), 74.0]], w = 1.0}, # 유도탄 다섯
		ice = {anim = 2, pace = 0.72, w = 1.2}, # 순간이동하고 발밑에 얼음 기둥
		rays = {anim = 3, pace = 0.75, w = 1.0, hold = [1.3, 0.9]}, # 내리쬐는 빛
		wall = {anim = 4, wind = [[0.0, 0.8, 0.75], [0.8, 1.3, 0.7]], omen = [["bands", 0.05, 0.8, 0], ["bands", 0.85, 1.3, 1, "hard"]], far = [280, 9999], w = 1.0}, # 구멍 뚫린 불덩이 벽
		meteor = {anim = 5, pace = 0.76, hold = [1.2, 2.6], ult = "유성우"}},
	assassin = {
		dash = {anim = 1, pace = 0.62, far = [140, 9999], w = 1.5, harder = 1}, # 꿰뚫는 돌진 두 번
		kunai = {anim = 2, pace = 0.8, wind = [[0.0, 0.44, 0.5], [0.44, 0.79, 0.55]], omen = [["rays", 0.02, 0.44], ["rays", 0.47, 0.79]], far = [200, 9999], w = 1.0}, # 표창 세 갈래
		smoke = {anim = 3, pace = 0.72, omen = [["area", 0.62, 1.3, Rect2(-225, -145, 450, 145)]], w = 1.1, hold = [0.5, 0.25]}, # 연막 뒤 기습
		fall_on = {anim = 4, pace = 0.68, omen = [["here", 0.35, 1.17, 95.0, 140.0]], w = 1.0, hold = [0.5, 0.45], away = [0.25, 0.45, 1.13, 1.22]}, # 머리 위에서 떨어지기
		flurry = {anim = 5, pace = 0.76, hold = [0.55, 2.9], ult = "그림자 난무"}},
}


const HOLE := [[0, 1, 2], [2, 3, 4, 5, 6, 7]] ## 불덩이 벽의 구멍: 아래에 있거나(서서 지나간다) 위에 있다(뛰어넘는다)

var _gaps := [0, 0]


func _moves() -> Dictionary:
	return MOVES[kind]


## 쏠 방향을 미리 긋는 줄 [시작, 방향, 길이]
func _rays() -> Array:
	var out := []
	match move:
		"aim":
			out.append([_bow() - position, Vector2.from_angle(_goal), 1500.0])
		"fan":
			var n := 7 if rage else 5
			for i in n:
				out.append([Vector2(facing * 70, -88), Vector2(facing, 0).rotated((i - (n - 1) / 2.0) * 0.24), 1000.0])
		"roll":
			for i in 3:
				out.append([Vector2(facing * 70, -88 - _extra_lift()), Vector2(facing, 0.28 + (i - 1) * 0.22).normalized(), 700.0])
		"kunai":
			var n := 5 if Game.hard else 3
			for i in n:
				out.append([Vector2(facing * 60, -70), Vector2.from_angle(_goal + (i - (n - 1) / 2.0) * 0.2), 900.0])
	return out


## 불덩이 벽이 지나갈 높이들
func _bands(n: int) -> Array:
	return range(8).filter(func(i: int) -> bool: return i not in HOLE[_gaps[n]]).map(func(i: int) -> float: return -28.0 - i * 52)


func hit(damage: float, knock: Vector2, heavy: bool) -> void:
	var front := signi(int(signf(-knock.x))) == facing
	if move == "guard" and mode == ATTACK and time > 0.18 and time < 1.4 and front:
		damage *= 0.1
		Game.main.fx.star(position + Vector2(facing * 70, -90), 0.6, Color("ffe9a0"))
		Game.sfx("clang", -2.0)
		time = maxf(time, 1.12) # 앞에서 때리면 곧바로 되찌른다
	super(damage, knock, heavy)


## 보통 공격을 튕겨내면 잠깐 비틀거린다. 필살기는 끊기지 않는다
func parried() -> void:
	super()
	if not _spec().has("ult") and is_on_floor():
		_enter(HURT)
		daze = 0.45
		velocity = Vector2.ZERO


func _act(to: Vector2, delta: float) -> void:
	call("do_" + move, to, delta)


# ── 기사 ──────────────────────────────

func do_charge(to: Vector2, _delta: float) -> void:
	if time < 0.3:
		_turn(to.x)
	if _once("roar", 0.05):
		Game.sfx("charge", -4.0)
	if time >= 0.5 and time < 1.12 and not _done.has("bump"):
		velocity.x = facing * (1050 if rage else 900)
		_touch(Rect2(-40, -140, 130, 140))
		if int(time * 60) % 6 == 0:
			Game.main.fx.puff(position + Vector2(-facing * 50, 0), 0.5)
		if time > 0.56 and is_on_wall():
			_done["bump"] = true
			velocity.x = -facing * 220
			weak = 1.3
			Game.shake(0.6)
			Game.sfx("boom", -7.0)
	if _again and time > 1.2 and not _done.has("bump"):
		_repeat(0.05)


func do_combo(to: Vector2, _delta: float) -> void:
	if time < 0.26 or time > 0.55 and time < 0.68 or time > 0.95 and time < 1.12:
		_turn(to.x)
	_slash(1, 0.45, Rect2(-10, -150, 190, 150), 420, [20, -80, 165, -0.5, 2.5], Color("a9c2ff"))
	_slash(2, 0.87, Rect2(-10, -190, 190, 170), 420, [20, -80, 165, 2.6, -0.3], Color("a9c2ff"))
	_slash(3, 1.34, Rect2(-10, -190, 220, 190), 640, [20, -85, 195, -0.9, 2.7], Color("ffe9a0"), 1.25)
	if rage and _once("after", 1.36):
		_shock(2, 480, false)


func do_guard(to: Vector2, _delta: float) -> void:
	if time < 0.2 or time > 0.9 and time < 1.2:
		_turn(to.x)
	if time >= 1.45 and time < 1.55:
		velocity.x = facing * 900
	if _once("thrust", 1.45):
		Game.sfx("stab", -1.0)
		Game.main.fx.thrust(position + Vector2(facing * 60, -75), Vector2(facing, 0), 260)
		if Game.hard:
			_wave(-50)
	if time >= 1.45 and time < 1.62:
		_touch(Rect2(0, -130, 240, 90), "landed", 1.2)


func _wave(high: float) -> void:
	Game.sfx("swing", 0.0, 0.05, 0.8)
	Shot.fire("wave", position + Vector2(facing * 90, high), Vector2(facing * 640, 0), {by = self, can_cut = false, radius = 36.0, damage = info.dmg, life = 2.6, size = 0.55})


func do_wave(to: Vector2, _delta: float) -> void:
	if time < 0.4:
		_turn(to.x)
	if _once("low", 0.56): # 뛰어넘는다
		_wave(-48)
	if _once("high", 1.42): # 서 있으면 머리 위로 지나간다
		_wave(-182)
	if Game.hard and _once("low2", 2.05):
		_wave(-48)


func do_quake(_to: Vector2, _delta: float) -> void:
	for i in 3:
		if _once("floor%d" % i, 0.5 + i * 0.88):
			Danger.ground(_ground.y, {wait = 0.74, live = 0.16, damage = info.dmg * 1.7, by = self})
		if _once("slam%d" % i, 1.24 + i * 0.88):
			_slam(0.8, 60)


# ── 궁수 ──────────────────────────────

func _bow() -> Vector2:
	return position + Vector2(facing * 70, -88)


func _arrow(way: Vector2, speed: float, gravity := 0.0) -> void:
	Shot.fire("arrow", _bow(), way * speed, {by = self, damage = info.dmg, size = 0.72, radius = 13.0, life = 3.0, gravity = gravity})


func do_aim(to: Vector2, _delta: float) -> void: # 쏘기 직전 0.5초 동안은 겨눈 곳이 바뀌지 않는다
	for i in 3:
		var at := 0.74 + i * 0.4
		if time > (0.0 if i == 0 else at - 0.4) and time < at - 0.3:
			_turn(to.x)
			_goal = (Game.main.player.center() - _bow()).angle()
		if _once("shot%d" % i, at):
			Game.sfx("bow", -2.0)
			_arrow(Vector2.from_angle(_goal), 1250)
			if Game.hard:
				_arrow(Vector2.from_angle(_goal), 900)


func do_fan(to: Vector2, _delta: float) -> void:
	if time < 0.5:
		_turn(to.x)
	if _once("draw", 0.2):
		Game.sfx("charge", -8.0)
	if _once("shot", 0.72):
		Game.sfx("bow", 0.0)
		var n := 7 if rage else 5
		for i in n:
			_arrow(Vector2(facing, 0).rotated((i - (n - 1) / 2.0) * 0.24), 640)


func do_roll(to: Vector2, _delta: float) -> void:
	if time < 0.3:
		_turn(to.x)
	var back := -facing if not _walled(-facing) else 0
	if time >= 0.32 and time < 1.0:
		velocity.x = back * 620
	if _once("shot", 0.66):
		Game.sfx("bow", -1.0)
		for i in 3:
			Shot.fire("arrow", _bow() + Vector2(0, -_extra_lift()), Vector2(facing, 0.28 + (i - 1) * 0.22).normalized() * 780, {by = self, damage = info.dmg, size = 0.72, radius = 13.0})


func do_rain(to: Vector2, _delta: float) -> void:
	if time < 0.4:
		_turn(to.x)
	for i in 3:
		if _once("up%d" % i, 0.65 + i * 0.22):
			Game.sfx("bow", -4.0)
			Shot.fire("arrow", position + Vector2(facing * 40, -170), Vector2(facing * 300, -1500), {harmless = true, size = 0.72, life = 0.6})
	if _once("fall", 1.0):
		_drop("arrow", 9 if Game.hard else 6, 125.0, 0.7, 0.08)


func do_storm(to: Vector2, _delta: float) -> void:
	if time < 0.6:
		_turn(to.x)
	var order := [0, 1, 0, 0, 1, 0, 1] if rage else [0, 1, 0, 1, 0, 0]
	for i in order.size():
		var y: float = _ground.y - (38 if order[i] == 0 else 178) # 낮으면 뛰고 높으면 그대로 선다
		if _once("line%d" % i, 0.5 + i * 0.86):
			for d: float in [-1, 1]:
				Danger.line(Vector2(position.x + d * 50, y), Vector2(130 if d < 0 else Game.main.room.width() - 130, y), {wide = 58.0 if order[i] == 0 else 92.0, wait = 0.62, live = 0.14, damage = info.dmg * 1.6, by = self, style = "arrow", sound = "bow", silent = d > 0})


# ── 전사 ──────────────────────────────

func do_chop(to: Vector2, _delta: float) -> void:
	if time < 0.45:
		_turn(to.x)
	if time > 0.66 and time < 0.76:
		velocity.x = facing * 480
	if _once("slam", 0.76):
		_slam(0.7, 130)
		_shock(3, 520, false)
		_swings.append([Vector2(facing * 10, -90), 190.0, -0.6, 2.5, Color("ffb0a0"), 0.0, facing])
	if time >= 0.72 and time < 0.88:
		_touch(Rect2(-10, -210, 235, 210), "landed", 1.25)


func do_spin(to: Vector2, delta: float) -> void:
	if time < 0.45:
		_turn(to.x)
	if time >= 0.5 and time < 2.05:
		_goal = move_toward(_goal if _done.has("go") else 0.0, signf(to.x) * (470 if Game.hard else 360), 900 * delta)
		_done["go"] = true
		velocity.x = _goal
		if int(time * 60) % 13 == 0:
			Game.sfx("swing", -6.0)
			_done.erase("landed")
		_touch(Rect2(-165, -125, 330, 100))
	if time >= 2.1: # 어지러워하는 빈틈
		weak = 1.5


func do_throw(to: Vector2, _delta: float) -> void:
	if time < 0.38:
		_turn(to.x)
	if _once("throw", 0.55):
		Game.sfx("swing", 0.0, 0.05, 0.7)
		for i in 2 if Game.hard else 1:
			Shot.fire("axe", position + Vector2(facing * 80, -62 - i * 150), Vector2(facing * 1950, 0), {by = self, can_cut = false, radius = 34.0, damage = info.dmg, size = 0.62, spin = 20.0 * facing, loop = 1.1, life = 2.0})


func do_leap(to: Vector2, _delta: float) -> void:
	if time < 0.5:
		_goal = clampf(Game.main.player.position.x, 200, Game.main.room.width() - 200)
		_turn(to.x)
	elif time < 1.04:
		if _once("jump", 0.5):
			Game.sfx("jump", 0.0)
			_done["speed"] = clampf((_goal - position.x) / 0.54, -1150, 1150) * pace()
		velocity.x = _done.speed
	if _once("land", 1.04):
		velocity.x = 0
		_slam(0.9)
		_shock(2, 460)
	if time >= 0.98 and time < 1.14:
		_touch(Rect2(-120, -150, 250, 150), "landed", 1.2)
	if _again and time > 1.42:
		_repeat(0.2)


func do_split(_to: Vector2, _delta: float) -> void:
	for i in 4 if Game.hard else 3:
		if _once("mark%d" % i, 0.3 + i * 0.88):
			var gap := 260.0
			var x := 60.0 + (gap / 2 if i % 2 else 0.0)
			while x < Game.main.room.width():
				if x > 130:
					Danger.column(x, _ground.y, 300, {wide = 128.0, wait = 0.75, live = 0.22, damage = info.dmg * 1.6, by = self, style = "rock", silent = x > 400})
				x += gap
		if _once("slam%d" % i, 1.05 + i * 0.88):
			_slam(0.8, 100)


# ── 마법사 ─────────────────────────────

func do_orbs(to: Vector2, _delta: float) -> void:
	_turn(to.x)
	for i in 5:
		if _once("orb%d" % i, 0.6 + i * 0.14):
			Game.sfx("cast", -6.0)
			var from := position + Vector2(facing * 80, -170)
			Shot.fire("orb", from, Vector2(facing, 0).rotated((i - 2) * 0.5) * 340, {by = self, homing = 1.9, damage = info.dmg * 0.8, size = 0.85, radius = 18.0, spin = 3.0, life = 3.4})


func do_ice(_to: Vector2, _delta: float) -> void:
	if _once("blink", 0.02):
		_teleport(_beside(randf_range(380, 520)))
	for i in 3:
		if _once("cast%d" % i, 0.42 + i * 0.47):
			var p := Game.main.player
			var x := p.position.x + p.velocity.x * 0.22
			for d: int in [-1, 0, 1] if Game.hard else [0]:
				Danger.column(x + d * 185, _ground.y, 250, {wide = 112.0, wait = 0.6, live = 0.24, damage = info.dmg, by = self, style = "ice", sound = "pop", silent = d != 0})


func do_rays(to: Vector2, _delta: float) -> void:
	_turn(to.x)
	for w in 3 if Game.hard or rage else 2:
		if _once("ray%d" % w, 0.4 + w * 0.85):
			var x := Game.main.player.position.x + (130 if w % 2 else 0)
			for i in range(-2, 3):
				Danger.column(x + i * 260, _ground.y, 900, {wide = 104.0, wait = 0.7, live = 0.26, damage = info.dmg, by = self, style = "light", color = Color("c77bff"), sound = "laser" if i == 0 else "", silent = i != 0})


func do_wall(to: Vector2, _delta: float) -> void:
	if _once("gaps", 0.0):
		_gaps = [randi() % 2, randi() % 2]
	if time < 0.5:
		_turn(to.x)
	for w in 2 if Game.hard else 1:
		if _once("wall%d" % w, 0.8 + w * 0.5):
			Game.sfx("cast", 0.0)
			var gap: int = _gaps[w] # 구멍이 아래에 있거나(서서 지나간다) 위에 있다(뛰어넘는다)
			for i in 8:
				if i in HOLE[gap]:
					continue
				Shot.fire("orb", Vector2(position.x + facing * 90, _ground.y - 28 - i * 52), Vector2(facing * 380, 0), {by = self, can_cut = false, damage = info.dmg, size = 1.1, radius = 22.0, spin = 4.0, life = 4.0})


func do_meteor(_to: Vector2, _delta: float) -> void:
	for i in 2:
		if _once("sky%d" % i, 0.35 + i * 2.1):
			Flood.start({style = "fire", spots = Flood.pick(3 if i == 0 else 2, 190.0), wide = 190.0, wait = 1.35, live = 0.55, damage = info.dmg * 1.9, by = self, color = Color("ff9a4a"), rain = true})


# ── 암살자 ─────────────────────────────

func do_dash(to: Vector2, _delta: float) -> void:
	for i in 2:
		var at := 0.64 + i * 0.6
		if time > at - 0.64 and time < at - 0.5:
			_turn(to.x)
		if _once("line%d" % i, at - 0.5):
			var y := _ground.y - 58
			var edge := 175.0 if facing < 0 else Game.main.room.width() - 175
			_goal = clampf(position.x + facing * 680, minf(edge, position.x), maxf(edge, position.x))
			_done["parried"] = true # 몸이 아니라 칼자국이 아프다
			Danger.line(Vector2(position.x, y), Vector2(_goal, y), {wide = 86.0, wait = 0.5, live = 0.1, damage = info.dmg * 1.1, by = self, style = "slash", color = Color("ff5fa8")})
		if time >= at and time < at + 0.09:
			if _once("go%d" % i, at):
				Game.sfx("dash", 0.0)
				Game.main.fx.slit(center(), Vector2(_goal, center().y))
			position.x = lerpf(position.x, _goal, 0.55)
	if _again and time > 1.42:
		_repeat(0.1)


func do_kunai(to: Vector2, _delta: float) -> void:
	for v in 2:
		var at := 0.44 + v * 0.35
		if time < at - 0.13 and (v == 0 or time > 0.44):
			_turn(to.x)
			_goal = (Game.main.player.center() - position - Vector2(facing * 60, -70)).angle()
		if _once("throw%d" % v, at):
			Game.sfx("swing", -4.0, 0.05, 1.4)
			var from := position + Vector2(facing * 60, -70)
			var way := Vector2.from_angle(_goal)
			var n := 5 if Game.hard else 3
			for i in n:
				Shot.fire("kunai", from, way.rotated((i - (n - 1) / 2.0) * 0.2) * 820, {by = self, damage = info.dmg * 0.8, size = 0.7, radius = 13.0})


func do_smoke(_to: Vector2, _delta: float) -> void:
	if time >= 0.3 and time < 1.06:
		if not veiled:
			_hide(true)
		if _once("where", 0.62): # 나타날 자리에 먼저 연기가 핀다
			var p := Game.main.player
			position.x = clampf(p.position.x - p.facing * 125, 180, Game.main.room.width() - 180)
			Game.sfx("warn", -6.0)
			Game.main.fx.puff(position + Vector2(0, -40), 1.8)
			Game.main.fx.say(position + Vector2(0, -150), "!", Color("ff5fa8"))
	elif veiled:
		_hide(false)
		_turn(Game.main.player.position.x - position.x)
	_slash(1, 1.3, Rect2(-20, -140, 210, 140), 620, [10, -65, 160, -0.6, 2.6], Color("ffc0dc"), 1.2)


func do_fall_on(_to: Vector2, delta: float) -> void:
	if _once("up", 0.25):
		Game.sfx("jump", -2.0)
	if time > 0.45 and time < 0.86:
		position.x = lerpf(position.x, clampf(Game.main.player.position.x, 180, Game.main.room.width() - 180), 1 - exp(-delta * 10))
	if _once("land", 1.22):
		_slam(0.6)
		for d: float in [-1, 1]:
			for i in 2:
				Shot.fire("kunai", position + Vector2(d * 40, -40 - i * 50), Vector2(d * 720, 0), {by = self, damage = info.dmg * 0.8, size = 0.7, radius = 13.0})
	if time >= 1.17 and time < 1.32:
		_touch(Rect2(-90, -120, 180, 120), "landed", 1.2)


func do_flurry(_to: Vector2, _delta: float) -> void:
	if time >= 0.5 and time < 3.1 and not veiled:
		_hide(true)
	elif time >= 3.1 and veiled:
		_teleport(_beside(240))
		_hide(false)
	var n := 9 if Game.hard else 6
	for i in n:
		if _once("cut%d" % i, 0.55 + i * (0.27 if Game.hard else 0.38)):
			var p := Game.main.player.center() + Vector2(Game.main.player.velocity.x * 0.12, 0)
			var way := Vector2.from_angle([0.0, 0.75, -0.75, 1.35, -0.35, 0.35, -1.1, 0.0, 1.1][i])
			var a := p - way * 760
			var b := p + way * 760
			Danger.line(a, b, {wide = 64.0, wait = 0.72, live = 0.1, damage = info.dmg * 1.35, by = self, style = "slash", color = Color("ff5fa8"), sound = "dash", silent = i % 2 == 1})
