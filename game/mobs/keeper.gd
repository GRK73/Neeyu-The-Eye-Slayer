class_name Keeper
extends Boss
## 2장 보스 마왕성 문지기. 가늘고 재빠르다. 열쇠로 문과 창살을 부려 설 자리를 고르게 한다.

const MOVES := {
	thrust = {anim = 1, pace = 0.65, wind = [[0.0, 0.44, 0.48]], omen = [["area", 0.02, 0.44, Rect2(-10, -165, 340, 135)], ["area", 0.5, 0.84, Rect2(-10, -165, 340, 135)], ["area", 0.9, 1.25, Rect2(-10, -165, 400, 135)]], far = [0, 380], w = 1.7}, # 세 번 찌르기
	gate = {anim = 2, pace = 0.5, far = [240, 9999], w = 1.2, again = [1, 2]}, # 문으로 사라졌다가 저편에서 꿰뚫기
	watch = {anim = 3, pace = 0.75, w = 1.0, harder = 1}, # 감시의 빛: 빛나는 자리로 들어간다
	bars = {anim = 4, pace = 0.76, w = 1.0, hold = [1.2, 0.8]}, # 쇠창살: 틈에 선다
	bolt = {anim = 5, pace = 0.68, w = 1.0, hold = [1.0, 0.9]}, # 빗장: 낮으면 뛰고 높으면 선다
	spin = {anim = 6, wind = [[0.0, 0.42, 0.48]], omen = [["area", 0.02, 0.42, Rect2(-190, -270, 380, 270)]], far = [0, 520], w = 1.0}, # 회전창
	lockdown = {anim = 7, pace = 0.76, hold = [1.9, 2.9], ult = "대문 봉쇄"}, # 움직이는 안전한 자리를 따라간다
}


func _moves() -> Dictionary:
	return MOVES


func _eyes() -> int:
	return 25


func _coins() -> int:
	return 25


## 열쇠창으로 앞을 꿰뚫는 줄
static func pierce(b: Boss, wait: float) -> float:
	var room := Game.main.room.width()
	var goal := clampf(b.position.x + b.facing * 900, 180, room - 180)
	Danger.line(Vector2(b.position.x, b._ground.y - 62), Vector2(goal, b._ground.y - 62), {wide = 92.0, wait = wait, live = 0.12, damage = b.info.dmg * 1.15, by = b, style = "slash", color = Color(b.info.color)})
	return goal


## 꿰뚫고 지나가는 순간: 잔상과 칼자국
static func lunge(b: Boss, goal: float) -> void:
	var fx := Game.main.fx
	fx.slit(b.center(), Vector2(goal, b.center().y))
	fx.rush(Vector2(b.position.x, b._ground.y - 62), goal)
	Game.shake(0.45)
	Game.kick(Vector2(signf(goal - b.position.x), 0), 0.8)


## 창살을 떨어뜨린다. 세 칸마다 하나씩 틈이 있다
static func bars(b: Boss, shift: int, wait: float) -> void:
	var i := 0
	var x := 170.0
	while x < Game.main.room.width() - 130:
		if (i + shift) % 3:
			Danger.column(x, b._ground.y, 620, {wide = 100.0, wait = wait, live = 0.34, damage = b.info.dmg, by = b, style = "bars", sound = "clang" if i % 4 == 0 else "", silent = i > 1})
		x += 112
		i += 1


func _act(to: Vector2, _delta: float) -> void:
	match move:
		"thrust":
			for i in 3:
				var at: float = [0.44, 0.84, 1.25][i]
				if time > at - 0.34 and time < at - 0.17:
					_turn(to.x)
				if time >= at - 0.06 and time < at + 0.05:
					velocity.x = facing * (900 if i == 2 else 560)
				if _once("stab%d" % i, at):
					Game.sfx("stab", -1.0)
					Game.main.fx.thrust(position + Vector2(facing * 90, -95 + [20, -30, 30][i]), Vector2(facing, 0), 250 if i < 2 else 330)
				if time >= at and time < at + 0.11:
					_touch(Rect2(-10, -165, 290 if i < 2 else 320, 135), "hit%d" % i)
		"gate":
			if _once("go", 0.0):
				var p := Game.main.player
				var far := 520.0 if absf(to.x) < 260 or _again % 2 else -520.0
				var x := p.position.x + (far if p.position.x + far < Game.main.room.width() - 200 and p.position.x + far > 200 else -far)
				Portal.open(Vector2(position.x, _ground.y), Color(info.color), 0.5)
				_teleport(x)
				Portal.open(Vector2(position.x, _ground.y), Color(info.color), 1.0)
				_goal = Keeper.pierce(self, 0.4)
				Portal.open(Vector2(_goal, _ground.y), Color(info.color), 1.25, 0.6)
				_done["parried"] = true
			if time >= 0.4 and time < 0.46:
				if _once("dash", 0.4):
					Game.sfx("dash", 0.0)
					Keeper.lunge(self, _goal)
				position.x = lerpf(position.x, _goal, 0.5)
			if _again and time > 0.62:
				_repeat(0.0)
		"watch":
			if _once("light", 0.25):
				Flood.start({spots = Flood.pick(2, 170.0), style = "keys", wide = 170.0, wait = 1.3, live = 0.5, damage = info.dmg * 1.35, by = self, color = Color("5fe0ff")})
			if _again and time > 2.2:
				_repeat(0.2)
		"bars":
			for i in 3 if rage or Game.hard else 2:
				if _once("drop%d" % i, 0.42 + i * 0.95):
					Game.sfx("gate", -4.0)
					Game.shake(0.3)
					Keeper.bars(self, i + randi() % 2, 0.8)
		"bolt":
			for i in 4 if rage else 3:
				if _once("bolt%d" % i, 0.5 + i * 0.86):
					var high := (i + _ults + int(_goal)) % 2 == 1 if i < 2 else randf() < 0.5
					Danger.line(Vector2(130, _ground.y - (178 if high else 36)), Vector2(Game.main.room.width() - 130, _ground.y - (178 if high else 36)), {wide = 92.0 if high else 56.0, wait = 0.62, live = 0.15, damage = info.dmg * 1.1, by = self, style = "latch", color = Color("ffcf3f"), sound = "slam"})
			if _once("reset", 2.0):
				_goal = randi() % 2
		"spin":
			if time < 0.38:
				_turn(to.x)
			if time >= 0.42 and time < 1.75:
				velocity.x = move_toward(velocity.x, signf(to.x) * (430 if rage else 340), 2400 * _delta + 2200 * _delta)
				if int(time * 60) % 12 == 0:
					Game.sfx("swing", -5.0, 0.05, 1.2)
					_done.erase("landed")
					var a := time * 15.0
					_swings.append([Vector2(0, -135), 215.0, a, a + 3.0, Color(info.color), 0.0, facing])
					_swings.append([Vector2(0, -135), 215.0, a + PI, a + PI + 3.0, Color("ffcf3f"), 0.0, facing])
				_touch(Rect2(-190, -270, 380, 240), "landed", 0.8)
		"lockdown":
			if _once("stamp", 0.62):
				_slam(0.9)
			if _once("lock", 0.7):
				var x: Array = Flood.pick(1, 210.0, 380.0)
				Flood.start({style = "gate", spots = x, wide = 210.0, wait = 1.35, live = 2.8, drift = [-1.0, 1.0].pick_random() * (200.0 if Game.hard else 150.0), damage = info.dmg * 1.6, by = self, color = Color("5fe0ff")})
