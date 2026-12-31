class_name Boss
extends Mob
## 군단장과 보스의 공통 뼈대. 어떤 공격을 언제 고르고, 얼마나 떠오르고, 언제 필살기를 쓰는지를 MOVES에 적어 두면
## 여기서 그대로 굴린다. 각 공격이 하는 일은 captain.gd · beast.gd · keeper.gd · king.gd의 _act에 있다.
## 시각은 모두 art/mobs의 동작과 같은 초 단위이고, hold로 멈춰 보여 주는 시간이 있으면 그만큼 밀린다.

const BOSSES := {
	knight = {name = "철벽 기사단장", hp = 3050, speed = 110, near = 300, dmg = 13, wait = 1.0, box = Vector2(62, 92), color = "5f8cf0", size = 1.45},
	archer = {name = "매눈 궁수단장", hp = 2850, speed = 130, near = 620, dmg = 11, wait = 0.95, box = Vector2(60, 88), color = "58c06a", size = 1.4},
	warrior = {name = "핏발 전사단장", hp = 3200, speed = 105, near = 280, dmg = 15, wait = 1.1, box = Vector2(68, 92), color = "ff3a4a", size = 1.55},
	mage = {name = "별점 마도단장", hp = 3050, speed = 90, near = 640, dmg = 11, wait = 1.0, box = Vector2(58, 104), color = "a14bff", size = 1.4},
	assassin = {name = "그늘눈 암살단장", hp = 3400, speed = 190, near = 330, dmg = 12, wait = 0.85, box = Vector2(58, 78), color = "ff5fa8", size = 1.4},
	boss1 = {name = "마왕의 소환물", hp = 7550, speed = 80, near = 420, dmg = 17, wait = 1.15, box = Vector2(92, 116), color = "ff2a3a", size = 2.0},
	boss2 = {name = "마왕성 문지기", hp = 7550, speed = 170, near = 340, dmg = 14, wait = 0.8, box = Vector2(54, 132), color = "5fe0ff", size = 1.35},
	boss3 = {name = "마왕", hp = 4800, speed = 110, near = 460, dmg = 14, wait = 0.85, box = Vector2(92, 128), color = "ffb020", size = 1.5},
}

var rage := false
var lives := 0 ## 체력을 다 깎아도 다시 일어나는 횟수(남은 페이즈)
var move := "" ## 지금 하는 공격의 이름
var weak := 1.0 ## 맞는 피해에 곱한다. 지쳐서 빈틈을 보일 때 1보다 크다
var rest := 0.0 ## 공격을 마치고 숨을 고르는 남은 시간. 이동안 그 자리에 서서 아무것도 하지 않는다
var tired := false ## 크게 지쳤다. 더 오래 서 있고 더 아프게 맞는다
var _spent := 0 ## 크게 지친 뒤로 한 공격의 수
var _held_back := 0.0 ## 날아다니는 탄이 사라지기를 기다린 시간
var veiled := false ## 연막 속이나 문 뒤로 사라져 맞지 않는다
var _last := ""
var _goal := 0.0
var _angle := 0.0
var _marks := [] ## 떨어질 자리 표시 [x, 남은 시간]
var _swings := [] ## 휘두른 자국 [가운데, 반지름, 시작 각도, 끝 각도, 색, 나이]
var _again := 0 ## 같은 공격을 몇 번 더 잇는지
var _ult_wait := 13.0
var _ults := 0


## 종류에 맞는 보스를 만든다
static func make(id: String) -> Boss:
	var b: Boss = {boss1 = Beast, boss2 = Keeper, boss3 = King}.get(id, Captain).new()
	b.kind = id
	return b


func _info() -> Dictionary:
	return BOSSES[kind].merged({armor = true})


const REST := 1.5 ## 보통 공격 뒤에 쉬는 시간
const REST_TIRED := 3.0 ## 세 번째 공격마다
const REST_ULT := 3.6 ## 필살기 뒤


## 공격 목록 {이름 = {anim 그림 번호, w 자주 쓰는 정도, far [가까운 거리, 먼 거리], hold [멈출 시각, 더 보여 줄 시간], beat [내려치는 순간의 그림, 첫 박자, 사이, 번, 앞, 뒤] 그 순간을 박자마다 되풀이해 보여 준다, pace 빠르기, wind [[언제부터, 언제까지, 그동안의 빠르기] …] 때리기 전에 한 박자 뜸을 들인다, omen 붉게 보여 주는 전조(_omens), leap [뜨는 시각, 내리는 시각, 높이], away [오르기 시작, 다 오름, 내려오기 시작, 땅], ult 필살기 이름}}
func _moves() -> Dictionary:
	return {}


func _act(_to: Vector2, _delta: float) -> void:
	pass


## 공격의 빠르기. 1보다 작으면 동작과 경고가 함께 느려져 박자는 그대로 맞고 피할 시간만 늘어난다(MOVES의 pace)
## 경고는 실제 시간으로 한 줄짜리 0.75초, 바닥 전체와 기둥 0.8초, 안전한 자리로 들어가기 1.7초보다 길어야 한다. test/warn_check.gd가 잰다
func pace() -> float:
	if mode != ATTACK:
		return 1.0
	var m := _spec()
	for w: Array in m.get("wind", []):
		if time >= w[0] and time < w[1]:
			return w[2]
	return m.get("pace", 1.0)


func _tough() -> float:
	return Game.boss_hp()


func _spec() -> Dictionary:
	return _moves().get(move, {})


func _coins() -> int:
	return 12


func _eyes() -> int:
	return 12


func _shift() -> Vector2:
	return Vector2(0, _extra_lift())


func _extra_lift() -> float:
	if mode != ATTACK:
		return 0.0
	var m := _spec()
	if m.has("leap"):
		var u := clampf((time - m.leap[0]) / (m.leap[1] - m.leap[0]), 0, 1)
		return m.leap[2] * 4 * u * (1 - u)
	if m.has("away"):
		var a: Array = m.away
		return 950 * (ease(clampf((time - a[0]) / (a[1] - a[0]), 0, 1), 2.0) - ease(clampf((time - a[2]) / (a[3] - a[2]), 0, 1), 1.6))
	return 0.0


func can_be_hit() -> bool:
	return super() and not veiled and _extra_lift() < 500


func hit(damage: float, knock: Vector2, heavy: bool) -> void:
	super(damage * weak, knock, heavy)
	if mode != DEAD and not rage and hp < info.hp * 0.5:
		_enrage()


func _enrage() -> void:
	rage = true
	info.wait *= 0.65
	info.speed *= 1.25
	_wait = 0.6
	_ult_wait = minf(_ult_wait, 0.0)
	Game.sfx("roar", 0.0)
	Game.shake(1.0)
	Game.main.fx.star(center(), 2.2, Color("ff5a6a"))
	Game.main.fx.say(center() + Vector2(0, -150), "눈이 뒤집혔다!", Color("ff8a9a"))


func _die(knock: Vector2) -> void:
	var fx := Game.main.fx
	for i in 5:
		fx.boom(center() + Vector2(randf_range(-110, 110), randf_range(-90, 90)))
	Game.sfx("boom", 0.0)
	Game.shake(1.0)
	super(knock)
	Danger.clear()
	for s: Shot in get_tree().get_nodes_in_group("shots"):
		s.queue_free()
	for m: Mob in get_tree().get_nodes_in_group("mobs"): # 불러낸 것들도 함께 스러진다
		m._die(Vector2.ZERO)


## 튕겨나도 하던 공격은 이어 가지만 그 공격에는 더 맞지 않는다
func parried() -> void:
	_done["landed"] = true
	_done["parried"] = true
	_goal = position.x # 꿰뚫고 지나가던 중이면 그 자리에 멈춘다
	_flash = 1.0


## 공격 하나를 마쳤다. 때릴 틈을 준다: 보통은 짧게 숨을 고르고, 세 번에 한 번과 필살기 뒤에는 크게 지친다
func _recover() -> void:
	_spent += 1
	var ult := _spec().has("ult")
	tired = ult or _spent >= 3
	rest = REST_ULT if ult else REST_TIRED if tired else REST
	rest *= (0.85 if rage else 1.0) * (0.85 if Game.hard else 1.0)
	rest += clampf((absf(Game.main.player.position.x - position.x) - 180) / 420, 0, 1.1) # 멀리 있으면 다가올 시간까지
	_held_back = 0.0
	_wait = info.wait * randf_range(0.35, 0.6)
	if tired:
		_spent = 0
		weak = 1.25
		Game.main.fx.say(center() + Vector2(0, -info.box.y * 0.5 * grow - 50), "지쳤다!", Color("ffe9a0"))


func _breathe(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, 1600 * delta)
	if not get_tree().get_nodes_in_group("dangers").is_empty(): # 앞 공격이 아직 남아 있으면 쉬는 시간을 재지 않는다
		return
	if _held_back < 1.2 and get_tree().get_nodes_in_group("shots").any(func(s: Shot) -> bool: return s.by == self and not s.back):
		_held_back += delta
		return
	rest -= delta
	_wait = maxf(_wait, 0.2)
	if rest <= 0.0:
		tired = false
		weak = 1.0


func _enter(next: int) -> void:
	var was := mode
	super(next)
	veiled = false
	weak = 1.0
	if next == ATTACK:
		rest = 0.0
		tired = false
	elif was == ATTACK and next == MOVE:
		_recover()
	elif rest > 0.0 and tired:
		weak = 1.25
	if _art:
		_art.visible = true


func _think(to: Vector2, delta: float) -> void:
	if Game.hp <= 0:
		velocity.x = move_toward(velocity.x, 0, 900 * delta)
		return
	if rest > 0.0:
		_breathe(delta)
		return
	_turn(to.x)
	var far := absf(to.x)
	if _wait <= 0.0 and is_on_floor() and not calm and get_tree().get_nodes_in_group("dangers").is_empty(): # 앞 공격의 자리가 남아 있으면 겹치지 않게 기다린다
		_choose(far)
		return
	var want := signf(to.x) if far > info.near * 0.6 else 0.0
	if info.near > 450 and far < 230: # 멀리서 싸우는 쪽은 거리를 두려고 한다
		want = -signf(to.x)
	if want and _walled(want):
		want = 0.0
	velocity.x = move_toward(velocity.x, want * info.speed, 900 * delta)


func _choose(far: float) -> void:
	var all := _moves()
	var odds := {}
	var total := 0.0
	for id: String in all:
		var m: Dictionary = all[id]
		if m.has("ult"):
			continue
		var r: Array = m.get("far", [0, 9999])
		odds[id] = m.get("w", 1.0) * (1.0 if far >= r[0] and far <= r[1] else 0.12) * (0.12 if id == _last else 1.0) # 같은 공격을 잇달아 하지 않는다
		total += odds[id]
	if _ult_wait <= 0.0:
		var big := all.keys().filter(func(id: String) -> bool: return all[id].has("ult"))
		_ult_wait = 15.0 if rage else 20.0
		_ults += 1
		_begin(big[_ults % big.size()])
		return
	var pick := randf() * total
	for id: String in odds:
		pick -= odds[id]
		if pick <= 0.0:
			_last = id
			break
	_begin(_last)


func _begin(id: String) -> void:
	move = id
	var m := _spec()
	attack_id = "attack" if m.anim == 1 else "attack%d" % m.anim
	_again = m.get("again", [0, 0])[int(rage)] + (m.get("harder", 0) if Game.hard else 0)
	_done.clear()
	_enter(ATTACK)
	if m.has("ult"):
		Game.sfx("warn", 0.0, 0.0)
		Game.main.fx.star(center(), 1.8, Color("ffe14a"))
		Game.main.fx.shock(center(), 1.6)
		Game.main.fx.say(center() + Vector2(0, -info.box.y * 0.5 * grow - 50), m.ult + "!", Color("ffe14a"))


## 같은 공격을 처음의 어느 순간부터 다시 한다
func _repeat(at: float) -> void:
	_again -= 1
	_done.clear()
	_enter(ATTACK)
	time = at


func _length() -> float:
	return super() + _spec().get("hold", [0, 0])[1]


func _pose() -> float:
	var h: Array = _spec().get("hold", [])
	if _spec().has("beat"):
		var b: Array = _spec().beat
		var i := clampf(roundf((time - b[1]) / b[2]), 0, b[3] - 1)
		if time < b[1] - b[4]:
			return minf(time, b[0] - b[4])
		if time < b[1] + b[2] * (b[3] - 1) + b[5]:
			return b[0] + clampf(time - b[1] - i * b[2], -b[4], b[5])
		return maxf(b[0] + b[5], time - h[1])
	if h.is_empty() or time < h[0]:
		return maxf(0.0, time)
	if time < h[0] + h[1]:
		return h[0] + 0.05 * sin(time * 17)
	return time - h[1]


## 몸 둘레나 앞의 판정. 한 공격에서 key마다 한 번만 맞는다
func _touch(r: Rect2, key := "landed", rate := 1.0) -> void:
	if facing < 0:
		r.position.x = -r.end.x
	r.position += position + Vector2(0, -_extra_lift())
	if not _done.has(key) and not _done.has("parried") and r.intersects(Game.main.player.hurt_rect()) and Game.main.player.hurt(info.dmg * rate, position.x, self):
		_done[key] = true


## 가까운 무기 휘두르기: at초에 앞으로 한 걸음 나가며 벤다
func _slash(n: int, at: float, r: Rect2, step: float, arc: Array, tint: Color, rate := 1.0) -> void:
	if time >= at - 0.08 and time < at + 0.03:
		velocity.x = facing * step
	if _once("slash%d" % n, at):
		Game.sfx("swing", -3.0)
		_swings.append([Vector2(facing * arc[0], arc[1]), arc[2], arc[3], arc[4], tint, 0.0, facing])
	if time >= at and time < at + 0.12:
		_touch(r, "hit%d" % n, rate)


## 땅을 타고 퍼지는 큰 충격파. 뛰어넘는다. power 2는 니유 허리, 3은 머리께까지 온다
func _shock(power: int, speed: float, both := true) -> void:
	for d: int in [-1, 1]:
		if not both and d != facing:
			continue
		Shot.fire("surge", position + Vector2(d * 90, 2), Vector2(d * speed, 0), {by = self, can_cut = false, radius = (100.0 if power < 3 else 112.0) * (1.25 if kind == "boss1" else 1.0), damage = info.dmg * 0.7, life = 1.15})


func _slam(power: float, ahead := 0.0) -> void:
	Game.main.fx.slam(position + Vector2(facing * ahead, 0))
	Game.main.fx.puff(position + Vector2(facing * ahead, 0), 2.0)
	Game.shake(power)
	Game.sfx("slam", 0.0)


func _teleport(x: float) -> void:
	var room := Game.main.room
	Game.main.fx.puff(position, 1.6)
	Game.main.fx.burst(center(), Color(info.color), 24)
	position.x = clampf(x, 220, room.width() - 220)
	Game.main.fx.star(center(), 1.4, Color(info.color).lerp(Color.WHITE, 0.5))
	Game.sfx("cast", -2.0)
	_turn(Game.main.player.position.x - position.x)


## 니유에게서 gap만큼 떨어진, 방이 더 넓은 쪽
func _beside(gap: float) -> float:
	var x := Game.main.player.position.x
	return x + (gap if x < Game.main.room.width() / 2 else -gap)


func _hide(on: bool) -> void:
	if veiled != on:
		veiled = on
		_art.visible = not on
		Game.main.fx.puff(position + Vector2(0, -50), 1.5)
		Game.main.fx.burst(center(), Color(info.color), 14)


## 떨어질 자리를 먼저 보여 주고 떨어뜨린다
func _drop(what: String, count: int, gap := 150.0, first := 0.8, each := 0.09) -> void:
	var p := Game.main.player
	var room := Game.main.room
	var big := what == "fall"
	for i in count:
		var x := clampf(p.position.x + (0.0 if i == 0 else (i - count / 2.0) * gap + randf_range(-40, 40)), 170, room.width() - 170)
		var wait := first + i * each
		_marks.append([x, wait + (0.45 if big else 0.32)])
		get_tree().create_timer(wait).timeout.connect(func() -> void:
			if is_instance_valid(self) and mode != DEAD and Game.main.room == room:
				Shot.fire(what, Vector2(x, _ground.y - 780), Vector2(0, 1150 if big else 1900), {by = self, gravity = 1400.0 if big else 400.0, damage = info.dmg * 0.85, size = 0.62 if big else 0.75, radius = 30.0 if big else 20.0, can_cut = not big}))


func _physics_process(delta: float) -> void:
	if mode == MOVE and rest <= 0.0 and Game.main.player.control:
		_ult_wait -= delta
	time -= delta * (1.0 - pace())
	super(delta)
	if mode == ATTACK:
		var list := _omens()
		for i in list.size():
			if time < list[i][2] and _once("omen%d" % i, list[i][1]):
				Game.sfx("warn", -11.0, 0.03)
	for m: Array in _marks:
		m[1] -= delta
	_marks = _marks.filter(func(m: Array) -> bool: return m[1] > 0)
	for w: Array in _swings:
		w[5] += delta
	_swings = _swings.filter(func(w: Array) -> bool: return w[5] < 0.18)


func _attack(to: Vector2, delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, 2200 * delta)
	_act(to, delta)
	position.x = clampf(position.x, 170, Game.main.room.width() - 170)


## 바닥에 붉은 자리를 깔지 않는 공격의 전조 [모양, 보이기 시작, 닿는 순간, …, ("hard" 실전에서만)]
## area 앞쪽이 +x인 네모 · land 내려앉을 자리(_goal)의 반너비와 높이 · here 바로 아래로 떨어질 자리 · rays _rays()의 줄 · ring 기운이 모이는 자리와 크기 · bands _bands()의 높이들 · waves 양옆으로 퍼질 충격파
func _omens() -> Array:
	return _spec().get("omen", []).filter(func(o: Array) -> bool: return Game.hard or not o[-1] is String or o[-1] != "hard")


func _rays() -> Array:
	return []


func _bands(_n: int) -> Array:
	return []


func _draw_omens() -> void:
	if mode != ATTACK or Game.hp <= 0:
		return
	for o: Array in _omens():
		if time < o[1] or time >= o[2]:
			continue
		var u: float = inverse_lerp(o[1], o[2], time)
		var k := 0.6 + 0.4 * sin(_clock * (20 + 24 * u))
		match o[0]:
			"area":
				var r: Rect2 = o[3]
				if facing < 0:
					r.position.x = -r.end.x
				_mark(r, u, k, facing if r.position.x * facing > -60 or facing < 0 and r.end.x < 60 else 0)
			"land", "here":
				var x: float = _goal - position.x if o[0] == "land" else 0.0
				_mark(Rect2(x - o[3], -o[4], o[3] * 2, o[4]), u, k, 0)
				draw_set_transform(Vector2(x, -4), 0, Vector2(1, 0.17))
				draw_arc(Vector2.ZERO, o[3], 0, TAU, 40, Color(1, 0.35, 0.4, 0.95), 12)
				draw_arc(Vector2.ZERO, o[3] * (1.7 - 0.7 * u), 0, TAU, 40, Color(1, 0.6, 0.5, u), 9)
				draw_set_transform(Vector2.ZERO)
				for i in 2: # 위에서 온다
					var y: float = -o[4] - 26 - i * 34 + 22 * fposmod(_clock * 2.2, 1.0)
					draw_polyline(PackedVector2Array([Vector2(x - 26, y - 16), Vector2(x, y), Vector2(x + 26, y - 16)]), Color(1, 0.8, 0.55, 0.9 - 0.35 * i), 9)
				if o[0] == "land":
					_ripples(x, o[3], u)
			"waves":
				_ripples(0.0, 90.0, u)
			"rays":
				for ray: Array in _rays():
					var to: Vector2 = ray[0] + ray[1] * ray[2]
					if to.y > 0 and ray[1].y > 0: # 땅에서 멈춘다
						to = ray[0] + ray[1] * (-ray[0].y / ray[1].y)
					draw_line(ray[0], to, Color(1, 0.25, 0.32, 0.22 + 0.2 * k), 15)
					draw_line(ray[0], ray[0].lerp(to, ease(u, 0.6)), Color(1, 0.62, 0.5, 0.55 + 0.4 * k), 4)
			"ring":
				var c: Vector2 = o[3] * Vector2(facing, 1)
				draw_circle(c, o[4] * u, Color(1, 0.22, 0.32, 0.3))
				draw_arc(c, o[4] * (1.9 - 0.9 * u), 0, TAU, 40, Color(1, 0.4, 0.42, 0.4 + 0.5 * u), 6)
				draw_arc(c, o[4], 0, TAU, 40, Color(1, 0.4, 0.42, 0.6 + 0.4 * k), 5)
			"bands":
				for y: float in _bands(o[3]):
					var r := Rect2(90, y - 25, 620, 50)
					if facing < 0:
						r.position.x = -r.end.x
					_mark(r, u, k, facing)


## 칠 자리 하나. 차오르다가 다 차면 온다. side가 있으면 몸에서 그쪽으로 차오른다
func _mark(r: Rect2, u: float, k: float, side: int) -> void:
	var left := 130.0 - position.x
	var right := Game.main.room.width() - 130.0 - position.x
	r = r.intersection(Rect2(left, -2000, right - left, 2001))
	if r.size.x < 4:
		return
	draw_rect(r, Color(1, 0.2, 0.28, 0.15 + 0.07 * k))
	var full := Rect2(r.position, Vector2(r.size.x * u, r.size.y))
	if side < 0:
		full.position.x = r.end.x - full.size.x
	elif side == 0:
		full.position.x = r.get_center().x - full.size.x / 2
	draw_rect(full, Color(1, 0.25, 0.3, 0.24))
	draw_rect(r, Color(1, 0.38, 0.42, 0.55 + 0.4 * k), false, 5)
	if u > 0.86: # 닿기 직전에 하얗게 번쩍인다
		draw_rect(r, Color(1, 0.95, 0.85, 0.5 * (u - 0.86) / 0.14))


## 내려찍은 뒤 양옆으로 충격파가 퍼진다는 표시
func _ripples(x: float, half: float, u: float) -> void:
	for d: float in [-1, 1]:
		for i in 4:
			var a := (1.0 - i * 0.2) * (0.35 + 0.65 * fposmod(_clock * 1.8 - i * 0.25, 1.0)) * minf(1, u * 3)
			var at := Vector2(x + d * (half + 34 + i * 52), -30)
			if at.x + position.x > 130 and at.x + position.x < Game.main.room.width() - 130:
				draw_polyline(PackedVector2Array([at + Vector2(-d * 12, -20), at + Vector2(d * 9, 0), at + Vector2(-d * 12, 20)]), Color(1, 0.45, 0.4, a), 9)


## 쉬는 동안 어깨로 숨을 쉰다. 크게 지치면 푹 꺼진다
func _show() -> void:
	super()
	if rest <= 0.0 or mode != MOVE:
		return
	var puff := 0.5 + 0.5 * sin(_clock * (7.0 if tired else 9.0))
	var k := (0.87 if tired else 0.97) - (0.05 if tired else 0.035) * puff
	_art.scale *= Vector2(2.0 - k, k)
	_art_at *= Vector2(2.0 - k, k)
	_art.position = _art_at


func _draw() -> void:
	_draw_omens()
	var h := _extra_lift()
	if not veiled:
		var wide: float = info.box.x * grow * 0.55 * (1.0 - clampf(h / 1300, 0, 0.45))
		draw_set_transform(Vector2(0, 2), 0, Vector2(1, 0.16))
		draw_circle(Vector2.ZERO, wide, Color(0.05, 0.02, 0.1, 0.35))
		if h > 60:
			draw_arc(Vector2.ZERO, wide * 1.25, 0, TAU, 40, Color(1, 0.3, 0.4, 0.5 + 0.4 * sin(time * 40)), 7)
		draw_set_transform(Vector2.ZERO)
	for m: Array in _marks:
		var at := Vector2(m[0] - position.x, 0)
		var k := 0.45 + 0.35 * sin(_clock * 30)
		draw_rect(Rect2(at + Vector2(-26, -700), Vector2(52, 700)), Color(1, 0.35, 0.3, 0.1 * k + 0.03))
		draw_set_transform(at, 0, Vector2(1, 0.2))
		draw_circle(Vector2.ZERO, 44, Color(1, 0.3, 0.3, k))
		draw_set_transform(Vector2.ZERO)
	for w: Array in _swings:
		_crescent(w)
	if rest > 0.0 and mode == MOVE: # 숨을 고르는 땀방울
		for i in 3:
			var u := fposmod(_clock * 1.3 + i / 3.0, 1.0)
			var side := -1.0 if i % 2 else 1.0
			var spot := Vector2(side * (info.box.x * grow * 0.42 + 26 * u), -info.box.y * grow * 0.86 - 22 * sin(PI * u) + 30 * u * u)
			for layer: Array in [[9.0, Fx.LINE], [6.0, Color("8fe6ff")]]:
				draw_circle(spot, layer[0] * (1 - 0.5 * u), Color(layer[1], 1 - u * u))
				draw_colored_polygon(PackedVector2Array([spot + Vector2(-layer[0] * 0.8, -2) * (1 - 0.5 * u), spot + Vector2(layer[0] * 0.8, -2) * (1 - 0.5 * u), spot + Vector2(0, -layer[0] * 2) * (1 - 0.5 * u)]), Color(layer[1], 1 - u * u))
	if weak > 1.0: # 빈틈: 머리 위로 별이 돈다
		for i in 3:
			var a := _clock * 6 + i * TAU / 3
			var spot := Vector2(cos(a) * 46, -info.box.y * grow - 26 + sin(a) * 12)
			var star: PackedVector2Array = []
			for j in 10:
				star.append(spot + Vector2.from_angle(j * TAU / 10 - PI / 2 + _clock * 3) * (15 if j % 2 == 0 else 7))
			draw_colored_polygon(star, Color("ffe14a"))
			star.append(star[0])
			draw_polyline(star, Fx.LINE, 3)


## 초승달 모양의 휘두른 자국. 각도는 위가 0이고 앞쪽이 양수다
func _crescent(w: Array) -> void:
	var u: float = w[5] / 0.18
	var outer: PackedVector2Array = []
	var inner: PackedVector2Array = []
	var head := lerpf(w[2], w[3], minf(1.0, u * 2.2))
	var tail := lerpf(w[2], w[3], maxf(0.0, u * 1.6 - 0.6))
	if absf(head - tail) < 0.05:
		return
	for i in 15:
		var k := i / 14.0
		var a := lerpf(tail, head, k)
		var dir := Vector2(sin(a) * w[6], -cos(a))
		outer.append(w[0] + dir * w[1])
		inner.append(w[0] + dir * (w[1] - w[1] * 0.34 * sin(PI * minf(k * 0.92 + 0.08, 1.0)) * (1 - 0.5 * u) - 1.5))
	inner.reverse()
	var all := outer + inner
	draw_colored_polygon(all, Color(w[4], 0.9 * (1 - u * u)))
	all.append(all[0])
	draw_polyline(all, Color(Fx.LINE, 1 - u), 4)
	draw_polyline(outer, Color(1, 1, 1, 1 - u), 5)
