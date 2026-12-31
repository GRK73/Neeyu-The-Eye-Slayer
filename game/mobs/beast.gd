class_name Beast
extends Boss
## 1장 보스 마왕의 소환물. 아주 크고 공격이 넓은 대신 읽기 쉽다.

const MOVES := {
	bite = {anim = 1, pace = 0.85, wind = [[0.0, 0.52, 0.52]], omen = [["area", 0.02, 0.6, Rect2(-40, -270, 500, 270)]], far = [0, 430], w = 1.6}, # 덥석
	crush = {anim = 2, pace = 0.75, omen = [["land", 0.05, 1.02, 165.0, 270.0]], w = 1.1, leap = [0.5, 1.1, 290], again = [0, 1]}, # 뛰어올라 깔아뭉개기
	charge = {anim = 3, wind = [[0.0, 0.55, 0.58]], omen = [["area", 0.02, 0.55, Rect2(-120, -270, 1090, 270)]], far = [260, 9999], w = 1.2}, # 돌진. 벽에 부딪히면 잠깐 빈틈
	quake = {anim = 2, pace = 0.76, hold = [0, 2.0], beat = [1.1, 1.1, 0.95, 3, 0.6, 0.25], ult = "대지진"}, # 바닥 전체가 세 번 운다. 뛰어서 넘긴다
	inhale = {anim = 4, wind = [[2.2, 3.0, 0.85]], omen = [["area", 2.2, 2.98, Rect2(-80, -330, 520, 330)]], ult = "빨아들이기"}, # 끌려가지 않게 달아나고, 뒤이은 큰 한입을 피한다
}


func _moves() -> Dictionary:
	return MOVES


func _eyes() -> int:
	return 25


func _coins() -> int:
	return 25


func _extra_lift() -> float:
	if move == "quake" and mode == ATTACK: # 박자마다 뛴다
		var i := clampf(floorf((time - 0.5) / 0.95), 0, 2)
		var u := clampf((time - 0.5 - i * 0.95) / 0.6, 0, 1)
		return 230 * 4 * u * (1 - u)
	return super()


func _act(to: Vector2, delta: float) -> void:
	match move:
		"bite":
			if time < 0.32:
				_turn(to.x)
			if _once("roar", 0.02):
				Game.sfx("roar", -5.0)
			if time >= 0.52 and time < 0.74:
				velocity.x = facing * 950
			if _once("snap", 0.74):
				Game.sfx("crunch", 0.0)
				Game.shake(0.5)
				if rage or Game.hard:
					_shock(3, 560, false)
			if time >= 0.6 and time < 1.0:
				_touch(Rect2(-40, -270, 300, 270))
		"crush":
			if time < 0.5:
				_goal = clampf(Game.main.player.position.x, 220, Game.main.room.width() - 220)
				_turn(to.x)
			elif time < 1.1:
				if _once("jump", 0.5):
					Game.sfx("jump", 0.0)
					_done["speed"] = clampf((_goal - position.x) / 0.6, -1150, 1150) * pace()
				velocity.x = _done.speed
			if _once("land", 1.1):
				velocity.x = 0
				_slam(1.0)
				_shock(3 if rage else 2, 480)
			if time >= 1.0 and time < 1.22:
				_touch(Rect2(-160, -260, 320, 260), "landed", 1.2)
			if _again and time > 1.42:
				_repeat(0.2)
		"charge":
			if time < 0.36:
				_turn(to.x)
			if _once("roar", 0.05):
				Game.sfx("roar", -3.0)
			if time >= 0.55 and time < 1.55 and not _done.has("bump"):
				velocity.x = facing * (980 if rage else 840)
				_touch(Rect2(-120, -270, 240, 270))
				if int(time * 60) % 6 == 0:
					Game.main.fx.puff(position + Vector2(-facing * 110, 0), 0.8)
				if time > 0.62 and is_on_wall():
					_bump()
		"quake":
			for i in 3:
				if _once("floor%d" % i, 0.38 + i * 0.95):
					Danger.ground(_ground.y, {wait = 0.72, live = 0.18, damage = info.dmg * 1.6, by = self})
				if _once("slam%d" % i, 1.1 + i * 0.95):
					_slam(1.0)
			if Game.hard and _once("rain", 1.2):
				_drop("fall", 5, 210.0, 0.8, 0.3)
		"inhale":
			if time < 2.4:
				_turn(to.x)
			if time > 0.6 and time < 2.95:
				weak = 1.3 # 크게 뜬 눈이 드러나 있다
				if fmod(time, 0.24) < delta:
					Game.sfx("swing_big", -12.0, 0.05, 0.6)
				var p := Game.main.player
				if p.state != p.DASH and p.state != p.DEAD and absf(to.x) > 60:
					p.move_and_collide(Vector2(-signf(to.x) * (215 if Game.hard else 175) * delta, 0))
			if _once("snap", 3.0):
				Game.sfx("crunch", 3.0)
				Game.shake(1.0)
				Game.main.fx.shock(position + Vector2(facing * 170, -170), 2.0)
			if time >= 2.98 and time < 3.16:
				velocity.x = facing * 500
				_touch(Rect2(-80, -330, 440, 330), "landed", 2.0)


func _bump() -> void:
	_done["bump"] = true
	velocity.x = -facing * 260
	weak = 1.4
	Game.shake(0.8)
	Game.sfx("boom", -5.0)
	Game.main.fx.star(position + Vector2(facing * 110, -160), 1.5, Color("ffe27a"))


## 돌진을 튕겨내면 벽에 부딪힌 것처럼 멈춘다
func parried() -> void:
	super()
	if move == "charge" and not _done.has("bump"):
		_bump()
