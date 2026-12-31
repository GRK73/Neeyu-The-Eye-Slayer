class_name Mob
extends CharacterBody2D
## 눈까리 몹. 그림은 구워 둔 프레임이고, 공격 판정 시각은 디자인 미리보기의 동작과 같은 초 단위를 쓴다.
## 원점은 발밑 땅. 나는 몹과 매달린 몹은 lift만큼 떠 있다.

signal gone(mob: Mob)

enum { SPAWN, MOVE, ATTACK, HURT, DEAD }

const UNIT := 0.39 ## 원본 1당 게임 px
const GRAVITY := 2200.0

## hp 체력 · speed 이동 속도 · step 걷기 한 배속의 속도 · near 공격을 시작하는 거리 · dmg 피해 · wait 다음 공격까지 · box 맞는 범위(폭, 높이) · hit 공격 [시작, 끝, 앞으로 닿는 거리, 높이]
## rush 공격 중 앞으로 나가는 구간 [시작, 끝, 속도] · lift 떠 있는 높이 · armor 맞아도 움찔하지 않음 · color 터질 때 색
const DATA := {
	basic = {hp = 30, speed = 85, near = 105, dmg = 8, wait = 1.3, box = Vector2(60, 84), hit = [0.42, 0.64, 95, 90], rush = [0.38, 0.52, 460], color = "ff3a4a"},
	worm = {hp = 42, speed = 50, near = 125, dmg = 10, wait = 1.6, box = Vector2(98, 52), hit = [0.72, 0.92, 100, 70], rush = [0.68, 0.82, 380], color = "ffb020"},
	laser = {hp = 34, speed = 0, near = 760, dmg = 14, wait = 2.0, box = Vector2(60, 92), color = "19d9ea"},
	wizard = {hp = 32, speed = 0, near = 720, dmg = 9, wait = 1.9, box = Vector2(62, 96), color = "ff4fae"},
	bat = {hp = 22, speed = 130, near = 190, dmg = 8, wait = 1.5, box = Vector2(64, 56), hit = [0.46, 0.9, 45, 76], rush = [0.35, 0.72, 430], lift = 62.0, color = "ffb020"},
	horn = {hp = 58, speed = 95, near = 250, dmg = 13, wait = 1.8, box = Vector2(66, 88), hit = [0.9, 1.02, 60, 90], armor = true, color = "a14bff"},
	cry = {hp = 36, speed = 0, near = 430, dmg = 7, wait = 1.7, box = Vector2(70, 60), color = "5fc8f0"},
	guard = {hp = 48, speed = 48, near = 125, dmg = 11, wait = 1.4, box = Vector2(70, 80), hit = [0.4, 0.72, 118, 60], rush = [0.38, 0.48, 330], color = "55dc1c"},
	bomb = {hp = 20, speed = 175, near = 85, dmg = 20, wait = 9.0, box = Vector2(58, 78), color = "ff5a12"},
	spider = {hp = 28, speed = 0, near = 95, dmg = 11, wait = 1.2, box = Vector2(66, 60), hit = [0.55, 0.85, 62, 80], lift = 118.0, color = "ff3a4a"},
	flower = {hp = 38, speed = 0, near = 640, dmg = 8, wait = 1.6, box = Vector2(64, 104), color = "ff7ab8"},
	bite = {hp = 170, speed = 78, near = 230, dmg = 16, wait = 1.1, box = Vector2(92, 118), hit = [0.6, 0.98, 120, 120], rush = [0.52, 0.72, 760], armor = true, color = "ff2a3a", size = 1.2},
}
const WALK_STEP := {basic = 0.9 * 0.8, worm = 0.45, horn = 1.2 * 0.8, guard = 0.6 * 0.5, bomb = 1.7, bite = 0.7 * 0.9, knight = 0.8, archer = 1.0, warrior = 0.7, assassin = 1.5, boss2 = 1.3}

## 실전에서 몇 마리마다 섞여 나오는 변종의 성질
const TRAITS := {
	swift = {name = "재빠른", color = "5fe0ff"},
	tough = {name = "굳센", color = "ffc83a"},
	burst = {name = "터지는", color = "ff6a3a"},
	split = {name = "갈라지는", color = "8dff6a"},
}

static var _frames := {}
static var _textures := {}

@export var kind := "basic"
@export var dummy := false ## 때려도 쓰러지지 않는 연습용

var info: Dictionary
var trait_id := "" ## 변종이면 그 성질
var hp := 1.0
var calm := false ## 다가오기만 하고 공격하지 않는다
var facing := -1
var mode := SPAWN
var time := 0.0 ## 지금 상태가 된 뒤 흐른 시간
var grow := 1.0
var _clock := 0.0
var _wait := 0.6
var _flash := 0.0
var _done := {} ## 이번 공격에서 이미 한 일
var _beam := 0.0
var _beam_length := 0.0
var _ceiling := -400.0
var _home := 0.0
var _home_at := Vector2.ZERO
var _ground := Vector2.ZERO ## 마지막으로 든든히 딛던 땅
var _art: Sprite2D
var _data: Dictionary
var _art_at := Vector2.ZERO
var _quake := 0.0 ## 맞은 뒤 부르르 떠는 시간
var _quake_size := 0.0
var _quake_turn := 1.0
var _last_x := 0.0
var _thrown := false ## 세게 맞아 날아가는 중. 벽에 부딪히면 한 번 더 다친다
var _held := false ## 벽이나 낭떠러지에 막혀 서 있다
var daze := 0.0 ## 맞고 더 오래 정신을 못 차리는 시간
var _lofted := false ## 어퍼컷에 높이 떴다. 떨어질 때까지 움직이지 못한다
var attack_id := "attack" ## 지금 하는 공격 그림. 보스는 attack2, attack3도 쓴다


func _ready() -> void:
	_art = Sprite2D.new()
	add_to_group("mobs")
	info = _info().duplicate()
	info.hp *= _tough()
	if trait_id != "":
		_mutate()
	grow = info.get("size", 1.0) * 1.15
	hp = info.hp
	warm(kind)
	_data = _frames[kind]
	collision_layer = 0
	collision_mask = 3
	z_index = 2
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(44, 56) * grow
	shape.shape = box
	shape.position.y = -28 * grow
	add_child(shape)
	_art.texture = _textures[kind][0]
	_art.region_enabled = true
	_art.centered = false
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://core/flash.gdshader")
	_art.material = mat
	add_child(_art)
	_home = position.x
	_ground = position
	_home_at = position
	_clock = randf() * 2.0
	_wait = randf_range(0.5, 1.2)
	if kind == "spider":
		var up := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(position + Vector2(0, -180), position + Vector2(0, -900), 3))
		_ceiling = up.position.y - position.y if up else -900.0
	_show()


## 변종: 더 크고 튼튼하고 아프다
func _mutate() -> void:
	info.hp *= 2.2
	info.dmg *= 1.3
	info.speed *= 1.2
	info.size = info.get("size", 1.0) * 1.25
	match trait_id:
		"swift":
			info.speed *= 1.45
			info.wait *= 0.55
		"tough":
			info.hp *= 1.35
			info.armor = true


## 변종이 쓰러지며 남기는 것
func _last_gift(at: Vector2) -> void:
	match trait_id:
		"burst":
			Danger.line(at + Vector2(-60, 0), at + Vector2(60, 0), {wide = 170.0, wait = 0.85, live = 0.1, damage = 16.0, style = "burst", sound = "boom"})
		"split":
			for d: float in [-1, 1]:
				Game.main.room.summon("basic", position + Vector2(d * 40, -8))


## 그림을 미리 불러 둔다. 싸우는 도중에 불러오면 화면이 한순간 멈춘다
static func warm(id: String) -> void:
	if _frames.is_empty():
		_frames = JSON.parse_string(FileAccess.get_file_as_string("res://mobs/art/frames.json"))
	if not DATA.has(id): # 군단장과 보스 그림은 커서 지금 싸울 것만 들고 있는다. 마왕은 두 모습(boss3, boss3b)을 함께
		for old: String in _textures.keys():
			if not DATA.has(old) and old.left(5) != id.left(5):
				_textures.erase(old)
	if not _textures.has(id): # 큰 그림은 여러 장에 나뉘어 있다
		_textures[id] = range(int(_frames[id].pages)).map(func(n: int) -> Texture2D: return load("res://mobs/art/%s%s.png" % [id, "_%d" % n if n else ""]))


func _info() -> Dictionary:
	return DATA[kind]


func can_be_hit() -> bool:
	return mode != DEAD and (mode != SPAWN or time > 0.25)


## 디자인 속 동작 때문에 몸이 움직인 만큼: [앞으로, 위로]
func _shift() -> Vector2:
	var p := time if mode == ATTACK else -1.0
	match kind:
		"basic": return grow * Vector2(37 * _pulse(p, 0.38, 0.5, 0.7, 1.1), 0)
		"bite": return Vector2(40 * _pulse(p, 0.55, 0.72, 1.05, 1.6), 0) * grow
		"worm": return grow * Vector2(28 * _pulse(p, 0.7, 0.84, 1.1, 1.6), 0)
		"horn": return Vector2(0, 48 * _jump(p) * grow + _extra_lift())
		"bat":
			var d := _pulse(p, 0.35, 0.68, 0.8, 1.4)
			return Vector2(46 * d, 52 * (1 - d) + 6) * grow + Vector2(0, _extra_lift())
		"spider":
			return Vector2(0, 56 * (1 - _pulse(p, 0.45, 0.66, 1.3, 2.1)) * grow + _extra_lift())
	return Vector2.ZERO


## 그림에 이미 들어 있지 않은, 게임이 더 들어 올리는 높이
func _extra_lift() -> float:
	var p := time if mode == ATTACK else -1.0
	match kind:
		"bat": return info.lift * (1 - _pulse(p, 0.35, 0.68, 0.8, 1.4)) + 8 * sin(_clock * 2.4)
		"spider": return info.lift * (1 - _pulse(p, 0.45, 0.66, 1.3, 2.1))
		"horn": return 56 * _jump(p)
	return 0.0


func _pulse(p: float, a: float, b: float, c: float, d: float) -> float:
	return smoothstep(a, b, p) * (1.0 - smoothstep(c, d, p)) if p >= 0 else 0.0


func _jump(p: float) -> float:
	return sin(PI * clampf((p - 0.32) / 0.6, 0, 1)) if p >= 0 else 0.0


func hurt_rect() -> Rect2:
	var b: Vector2 = info.box * grow
	var s := _shift()
	return Rect2(position + Vector2(s.x * facing - b.x / 2, -b.y - s.y), b)


## 장과 난이도에 따라 체력에 곱하는 값
func _tough() -> float:
	return Game.mob_hp()


func center() -> Vector2:
	return hurt_rect().get_center()


func hit(damage: float, knock: Vector2, heavy: bool) -> void:
	var fx := Game.main.fx
	var front := signi(int(signf(-knock.x))) == facing
	if kind == "guard" and front and not heavy and (mode != ATTACK or time < 0.36) and mode != HURT:
		damage *= 0.2 # 방패로 막았다. 뒤로 돌아가거나 내려찍거나, 찌르는 순간을 노려야 한다
		velocity.x = knock.x * 0.5
		fx.star(position + Vector2(facing * 38, -40), 0.4, Color("ffe9a0"))
		Game.sfx("clang", -4.0)
	else:
		_flash = 1.0
		var tough: bool = info.get("armor", false)
		velocity = Vector2(knock.x * (0.25 if tough else 1.0), 0.0 if tough or info.has("lift") or info.speed == 0 else knock.y)
		if not tough and not dummy:
			_enter(HURT)
			_thrown = heavy and absf(knock.x) > 280
			_lofted = velocity.y < -600 or _lofted and velocity.y < 0
		var b := hurt_rect()
		var spot := center() + Vector2(-signf(knock.x) * b.size.x * 0.22, randf_range(-0.14, 0.14) * b.size.y) # 때린 쪽에 가까운 자리
		fx.cut(spot, knock, (1.25 if heavy else 0.75) * (1.0 + 0.05 * Game.level), Weapons.glow())
		for i in Game.level + int(heavy) * 2 if Game.level >= 2 else 0: # 강화할수록 별이 더 튄다
			fx.twinkle(spot + Vector2(randf_range(-20, 20), randf_range(-20, 20)), Weapons.glow() if i % 2 else Color.WHITE, randf_range(0.8, 1.5), Vector2(signf(knock.x) * randf_range(20, 260), randf_range(-260, 60)))
		fx.star(spot, 0.8 if heavy else 0.45)
		if heavy:
			fx.shock(spot, 0.75)
		fx.burst(center(), Color(info.color), 12 if heavy else 6, Vector2(signf(knock.x), -0.5))
		Game.hit_sound(heavy)
		Game.kick(Vector2(knock.x, knock.y * 0.4), 0.9 if heavy else 0.35)
	_quake = 0.26 if heavy else 0.16
	_quake_size = 11.0 if heavy else 6.0
	fx.number(center() + Vector2(randf_range(-16, 16), -info.box.y * 0.5 * grow - 12), damage, Color("ffe14a") if heavy else Color.WHITE, 1.35 if heavy else 1.0)
	Game.damaged.emit(self, damage)
	if dummy:
		return
	hp -= damage
	if hp <= 0:
		_die(knock)


## 권갑에 공격이 튕겨났다. 하던 공격이 끊기고 잠깐 비틀거린다(보스는 boss.gd에서 따로)
func parried() -> void:
	_done["landed"] = true
	_done["parried"] = true
	_flash = 1.0
	_enter(HURT)
	daze = 0.5
	velocity = Vector2.ZERO


func _die(knock: Vector2) -> void:
	mode = DEAD
	remove_from_group("mobs")
	var fx := Game.main.fx
	var at := center()
	fx.star(at, 0.95 * grow, Color("fff6c8"))
	fx.puff(position, 0.9 * grow)
	Game.sfx("kill", -2.0)
	Game.sfx("thump", -3.0)
	Game.hitstop(0.1 if grow < 1.3 else 0.35)
	if grow < 1.3 and knock != Vector2.ZERO: # 맞은 쪽으로 날아가다 터진다
		Corpse.throw(_art, at, knock, Color(info.color))
	else:
		Corpse.pop(at, knock, Color(info.color), grow)
	Game.kills += 1
	_spill("coin", _coins(), at) # 금화는 대부분 방을 정리할 때 나온다
	_spill("eye", _eyes() + (3 if trait_id != "" else 0), at)
	_last_gift(at)
	if randf() < 0.02 and not self is Boss: # 드물게 물약을 흘린다
		Pickup.drop("heal", at)
	gone.emit(self)
	queue_free()


func _coins() -> int:
	return 6 if kind == "bite" else randi_range(0, 1)


## 떨어뜨리는 눈구슬(영구 재화)
func _eyes() -> int:
	return 3 if kind == "bite" else int(randf() < 0.18)


func _spill(what: String, count: int, at: Vector2) -> void:
	if Game.main.room.held: # 훈련장에서는 재화가 나오지 않는다
		return
	for i in count:
		Pickup.drop(what, at, Vector2(randf_range(-190, 190), randf_range(-520, -280)) * (1.3 if self is Boss else 1.0))


## 화면이 멈춘 동안에도 맞은 몹은 떤다. 땅에서는 좌우로, 공중에서는 위아래로. 맞는 범위는 움직이지 않는다
func _process(_delta: float) -> void:
	if _quake <= 0.0:
		return
	_quake -= Game.real_delta
	_quake_size *= exp(-Game.real_delta * 7)
	_quake_turn = -_quake_turn
	var k := _quake_size * _quake_turn if _quake > 0.0 else 0.0
	_art.position = _art_at + (Vector2(k, 0) if is_on_floor() else Vector2(0, k))


## 날아가다 벽에 부딪혔다
func _hit_wall() -> void:
	_thrown = false
	var side := signf(_last_x)
	var fx := Game.main.fx
	fx.star(center() + Vector2(side * 30, 0), 0.7, Color("ffe14a"))
	fx.puff(center() + Vector2(side * 30, 20), 0.9)
	Game.sfx("thump", 0.0)
	Game.hitstop(0.07)
	Game.kick(Vector2(side, 0), 0.7)
	hp -= 8.0
	Game.damaged.emit(self, 8.0)
	fx.number(center() + Vector2(0, -info.box.y * 0.5 * grow - 12), 8, Color("ffb84d"), 1.1)
	_flash = 1.0
	_quake = 0.2
	_quake_size = 9.0
	velocity = Vector2(-side * 150, -200)
	if hp <= 0:
		_die(velocity)


func _physics_process(delta: float) -> void:
	time += delta
	_clock += delta
	_wait -= delta
	_flash = maxf(0.0, _flash - delta * 6.0)
	var player := Game.main.player
	var to := player.position - position
	var fly := kind == "bat"
	match mode:
		SPAWN:
			velocity.x = 0
			if time > 0.45:
				_enter(MOVE)
		MOVE:
			if not dummy:
				_think(to, delta)
		ATTACK:
			_attack(to, delta)
			if time >= _length() and mode == ATTACK:
				_wait = info.wait * randf_range(0.75, 1.3)
				_enter(MOVE)
		HURT:
			velocity.x = move_toward(velocity.x, 0, 900 * delta)
			if _thrown and is_on_wall() and signf(get_wall_normal().x) == -signf(_last_x) and absf(_last_x) > 230:
				_hit_wall()
				return
			_last_x = velocity.x
			if time > 0.28 + daze and not (_lofted and not is_on_floor() and time < 1.6):
				_lofted = false
				daze = 0.0
				_wait = maxf(_wait, 0.35)
				_enter(MOVE)
	if fly:
		var goal := clampf(player.position.y - position.y, -400, 400) if mode == MOVE else 0.0
		velocity.y = move_toward(velocity.y, clampf(goal * 1.6, -150, 150), 700 * delta)
		if dummy: # 맞고 밀려나도 제자리로 돌아온다
			velocity = velocity.lerp((_home_at - position) * 5.0, 1 - exp(-delta * 6))
		position += velocity * delta
		position = position.clamp(Vector2(160, 200), Vector2(Game.main.room.width() - 160, Game.main.room.bottom() - 60))
	else:
		velocity.y = minf(velocity.y + GRAVITY * (0.72 if _lofted else 1.0) * delta, 1000)
		if dummy or info.speed == 0:
			velocity.x = move_toward(velocity.x, 0, 1200 * delta)
			if kind in ["spider", "flower"] or dummy:
				velocity.x = 0
		move_and_slide()
		if is_on_floor() and Game.main.room.firm(position):
			_ground = position
		if position.y > Game.main.room.bottom() + 120: # 구덩이에 빠졌다. 금화는 구멍 바깥 땅에 떨어진다
			position = _ground
			_die(Vector2.ZERO)
			return
	_show()


func _think(to: Vector2, delta: float) -> void:
	var seen := absf(to.x) < 950 and absf(to.y) < 420 and Game.hp > 0
	var level := absf(to.y) < 110 or kind in ["wizard", "flower", "cry", "bat"]
	if seen and not calm and _wait <= 0.0 and absf(to.x) < info.near and level and (is_on_floor() or kind == "bat"):
		_turn(to.x)
		_done.clear()
		_enter(ATTACK)
		return
	var want := 0.0
	if info.speed > 0:
		if seen and absf(to.x) > info.near * 0.7:
			want = signf(to.x)
		elif not seen and absf(position.x - _home) > 120:
			want = signf(_home - position.x)
		elif not seen:
			want = float(facing) if fmod(_clock, 5.0) < 2.6 else 0.0
	_held = false
	if want and kind != "bat" and is_on_floor() and (_walled(want) or _cliff(want) or _queued(want)):
		if not seen:
			_turn(-want)
		_held = seen
		want = 0.0
	# 다른 몹과 한 점에 겹치지 않게 조금씩 밀어낸다
	var push := 0.0
	for other: Mob in get_tree().get_nodes_in_group("mobs"):
		var gap := position.x - other.position.x
		if other != self and absf(gap) < 52 and absf(position.y - other.position.y) < 60 and info.speed > 0:
			push += (1.0 if gap > 0 or gap == 0 and get_index() > other.get_index() else -1.0) * (52 - absf(gap)) * 2.0
	velocity.x = move_toward(velocity.x, want * info.speed + push, 900 * delta)
	if want:
		_turn(want)
	elif seen:
		_turn(to.x)


## 바로 앞이 벽인가. 닿았는지(is_on_wall)로 보면 멈추는 순간 떨어진 것이 되어 걷다 서다를 되풀이한다
func _walled(d: float) -> bool:
	return test_move(Transform2D(0, position + Vector2(0, -4)), Vector2(d * 5, 0))


## 벽이나 낭떠러지에 막혀 선 몹의 바로 뒤인가. 밀치지 않고 뒤에 줄을 선다
func _queued(d: float) -> bool:
	for other: Mob in get_tree().get_nodes_in_group("mobs"):
		var ahead := (other.position.x - position.x) * d
		if other != self and other._held and other.mode == MOVE and ahead > 0 and ahead < 56 and absf(position.y - other.position.y) < 60:
			return true
	return false


func _cliff(d: float) -> bool:
	var from := position + Vector2(d * 34, -10)
	return get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 90), 3)).is_empty()


func _once(id: String, at: float) -> bool:
	if time >= at and not _done.has(id):
		_done[id] = true
		return true
	return false


func _attack(to: Vector2, delta: float) -> void:
	var room := Game.main.room
	var fx := Game.main.fx
	velocity.x = move_toward(velocity.x, 0, 1500 * delta)
	if info.has("rush"):
		var r: Array = info.rush
		if time < r[0] - 0.15:
			_turn(to.x)
		if time >= r[0] and time < r[1]:
			velocity.x = facing * r[2]
			if kind != "bat" and _cliff(facing):
				velocity.x = 0
	match kind:
		"laser":
			if time < 0.7:
				_turn(to.x)
			if _once("charge", 0.1):
				Game.sfx("charge", -10.0)
			if _once("fire", 0.95):
				Game.sfx("laser", -5.0)
				Game.shake(0.3)
			_beam = smoothstep(0.93, 1.0, time) * (1.0 - smoothstep(1.52, 1.65, time))
			var from := position + Vector2(0, -61 * grow)
			var ray := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(facing * 1700, 0), 1))
			_beam_length = absf(ray.position.x - from.x) if ray else 1700.0
			if _beam > 0.5:
				var x := from.x if facing > 0 else from.x - _beam_length
				if Rect2(x, from.y - 12, _beam_length, 24).intersects(Game.main.player.hurt_rect()):
					Game.main.player.hurt(info.dmg, position.x, self)
				if ray and randf() < 0.5:
					fx.burst(ray.position, Color("9ffbff"), 1, Vector2(-facing, -0.4))
		"wizard":
			if time < 0.6:
				_turn(to.x)
			for i in 3:
				if _once("shot%d" % i, 0.68 + i * 0.16):
					var at := position + Vector2(facing * 46, -92) * grow
					Shot.fire("orb", at, (Game.main.player.center() - at).normalized().rotated((i - 1) * 0.3) * 330, {by = self, homing = 1.5, damage = info.dmg, size = 0.55, spin = 3.0, life = 3.4})
					Game.sfx("cast", -8.0)
		"flower":
			_turn(to.x)
			for i in 3:
				if _once("shot%d" % i, 0.56 + i * 0.3):
					var at := position + Vector2(facing * 26, -76) * grow
					var aim := Game.main.player.center() - at
					var fly := clampf(absf(aim.x) / 420.0, 0.45, 1.3)
					Shot.fire("seed", at, Vector2(aim.x / fly, aim.y / fly - 0.5 * 900 * fly), {by = self, gravity = 900.0, damage = info.dmg, size = 0.55, spin = -8.0 * facing})
					Game.sfx("pop", -7.0)
		"cry":
			if _once("sob", 0.3):
				Game.sfx("cast", -12.0, 0.2)
			for i in 5:
				if _once("tear%d" % i, 0.45 + i * 0.1):
					Shot.fire("tear", position + Vector2(facing * 14, -66) * grow, Vector2(facing * (90 + i * 85) + randf_range(-20, 20), -560 - i * 18), {by = self, gravity = 1150.0, damage = info.dmg, size = 0.55, radius = 13.0})
		"horn":
			if time < 0.34:
				_turn(to.x)
				_done["vx"] = clampf(to.x / 0.6, -300, 300)
			elif time < 0.92:
				velocity.x = _done.get("vx", 0.0)
				if _cliff(signf(velocity.x)):
					velocity.x = 0
			else:
				velocity.x = 0
			if _once("slam", 0.92):
				for d: int in [-1, 1]:
					for i in 2:
						Shot.fire("spike", position + Vector2(d * (30 + i * 26), 0), Vector2(d * 420, 0), {by = self, can_cut = false, radius = 20.0, damage = 9, life = 0.62, size = 0.9 - i * 0.25})
				Game.shake(0.4)
				Game.sfx("slam", -5.0)
		"bomb":
			velocity.x = move_toward(velocity.x, facing * 70.0 if time < 0.7 else 0.0, 900 * delta)
			if _once("hiss", 0.0):
				Game.sfx("charge", -6.0)
			if _once("boom", 1.0):
				Game.sfx("boom", -1.0)
				Game.shake(0.7)
				fx.boom(position + Vector2(0, -40))
				if (Game.main.player.center() - center()).length() < 125:
					Game.main.player.hurt(info.dmg, position.x, self)
				for m: Mob in get_tree().get_nodes_in_group("mobs"): # 다른 몹도 휘말린다
					if m != self and m.center().distance_to(center()) < 125:
						m.hit(30, Vector2(signf(m.position.x - position.x) * 420, -300), true)
				mode = DEAD
				remove_from_group("mobs")
				gone.emit(self)
				queue_free()
				return
		"bite":
			if _once("roar", 0.02):
				Game.sfx("roar", -5.0)
			if _once("snap", 0.74):
				Game.sfx("hit_big", -3.0)
				Game.shake(0.35)
				if hp < info.hp * 0.55: # 절반 아래로 깎이면 물 때마다 충격파를 낸다
					for i in 3:
						Shot.fire("spike", position + Vector2(facing * (70 + i * 30), 0), Vector2(facing * 520, 0), {by = self, can_cut = false, radius = 22.0, damage = 10, life = 0.8, size = 1.0 - i * 0.2})
		"spider", "bat", "basic", "worm", "guard":
			if _once("sound", info.hit[0]):
				Game.sfx("land" if kind == "spider" else "swing", -9.0, 0.2)
	if info.has("hit") and time >= info.hit[0] and time < info.hit[1] and not _done.has("landed"):
		var reach: float = info.hit[2] * grow
		var tall: float = info.hit[3] * grow
		var r := Rect2(position + Vector2(-20 if facing > 0 else -reach + 20, -tall), Vector2(reach, tall))
		if kind in ["spider", "horn", "bat"]:
			r = Rect2(position + Vector2(-reach, -tall), Vector2(reach * 2, tall))
		if r.intersects(Game.main.player.hurt_rect()) and Game.main.player.hurt(info.dmg, position.x, self):
			_done["landed"] = true
	if position.x < 0 or position.x > room.width():
		position.x = clampf(position.x, 80, room.width() - 80)


func _length() -> float:
	var a: Dictionary = _data.anims[attack_id]
	return a.count / a.fps


func _enter(next: int) -> void:
	mode = next
	time = 0.0
	_beam = 0.0


func _turn(x: float) -> void:
	if x:
		facing = 1 if x > 0 else -1


## 공격 그림의 어느 순간을 보여 줄지
func _pose() -> float:
	return time


## 상태에 맞는 프레임을 고른다
func _show() -> void:
	var id := "move"
	var t := _clock
	match mode:
		ATTACK:
			id = attack_id
			t = _pose()
		HURT:
			id = "hurt"
		_:
			if _data.anims.has("stand") and absf(velocity.x) < 12:
				id = "stand"
			elif WALK_STEP.has(kind):
				t = _clock * clampf(absf(velocity.x) / (88 * WALK_STEP[kind] * UNIT * grow), 0.8, 2.8)
	var a: Dictionary = _data.anims[id]
	var i := int(t * a.fps)
	i = mini(i, a.count - 1) if mode == ATTACK else i % int(a.count)
	var f: Array = _data.frames[a.start + i]
	var s: float = UNIT / _data.scale * grow
	var pop := 1.0
	if mode == SPAWN:
		pop = ease(clampf(time / 0.3, 0.05, 1), 0.4) * (1.0 + 0.2 * sin(clampf(time / 0.45, 0, 1) * PI))
	var squash := Vector2.ONE
	if mode == HURT or dummy and _flash > 0:
		var k := pow(1 - clampf((time if mode == HURT else 1 - _flash) / 0.28, 0, 1), 2)
		squash = Vector2(1 - 0.22 * k, 1 + 0.18 * k)
	_art.texture = _textures[kind][int(f[6])]
	_art.region_rect = Rect2(f[0], f[1], f[2], f[3])
	_art.scale = Vector2(s * -facing, s) * pop * squash
	_art_at = Vector2(f[4], f[5]) * _art.scale + Vector2(0, -_extra_lift())
	_art.position = _art_at
	(_art.material as ShaderMaterial).set_shader_parameter("flash", _flash)
	queue_redraw()


func _draw() -> void:
	# 변종의 기운, 그림자, 거미줄, 레이저
	if trait_id != "":
		var tint := Color(TRAITS[trait_id].color)
		var c := Vector2(_shift().x * facing, -info.box.y * grow / 2 - _shift().y)
		for i in 3:
			draw_circle(c, info.box.y * grow * (0.62 + 0.13 * i + 0.03 * sin(_clock * 7 + i)), Color(tint, 0.2 - 0.05 * i))
		for i in 6:
			var a := _clock * 1.6 + i * TAU / 6
			draw_circle(c + Vector2(cos(a), sin(a)) * info.box.y * grow * (0.72 + 0.08 * sin(_clock * 5 + i * 2)), 5, tint)
		var label: String = TRAITS[trait_id].name
		var w := Game.font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var spot := c + Vector2(-w / 2, -info.box.y * grow * 0.5 - 26)
		draw_string_outline(Game.font, spot, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 8, Fx.LINE)
		draw_string(Game.font, spot, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, tint)
	if kind != "cry":
		var h := _shift().y
		draw_set_transform(Vector2(_shift().x * facing, 2), 0, Vector2(1, 0.16))
		draw_circle(Vector2.ZERO, (34 if kind != "worm" else 58) * grow * (1.0 - clampf(h / 420, 0, 0.6)), Color(0.05, 0.02, 0.1, 0.35))
		draw_set_transform(Vector2.ZERO)
	if kind == "spider":
		draw_line(Vector2(0, _ceiling), Vector2(0, -_shift().y - 54), Color(1, 1, 1, 0.75), 2.0)
	if kind == "laser" and mode == ATTACK:
		var y := -61.0 * grow
		if _beam <= 0.0 and time > 0.3 and time < 0.95: # 쏘기 전 조준선
			draw_line(Vector2(facing * 12, y), Vector2(facing * _beam_length, y), Color(1, 0.25, 0.35, 0.35 + 0.35 * sin(time * 50)), 2.0)
		elif _beam > 0.0:
			var w := _beam * (1 + 0.12 * sin(time * 60))
			for layer: Array in [[36, Color(0, 0.9, 1, 0.3)], [25, Color("3b0014")], [20, Color("19d9ea")], [11, Color("d8fffb")], [5, Color.WHITE]]:
				draw_line(Vector2(facing * 12, y), Vector2(facing * _beam_length, y), layer[1], layer[0] * w)
