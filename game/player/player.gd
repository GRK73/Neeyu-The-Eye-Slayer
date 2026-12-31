class_name Player
extends CharacterBody2D
## 니유. 이동·2단 점프·회피·3연속 공격·공중 공격·스킬. 무기의 성격은 weapons.gd에 있다.
## 공격 판정 시각은 동작 데이터의 hit_on / hit_off / cancel을 그대로 쓴다.

signal died
signal struck(area: Rect2) ## 무기 판정이 나갔다

enum { MOVE, ATTACK, DASH, HURT, DEAD }

const SIZE := 0.1785 ## 그림 크기 배율
const SPEED := 318.0
const CAST_SPEED := 225.0 ## 지팡이로 공격하면서 걷는 속도
const RUN_PACE := 0.7 ## 이동 속도에 견준 발놀림 빠르기. 1이면 발이 땅에 꼭 붙고, 낮추면 느긋해진다
const JUMP := 980.0
const AIR_JUMP := 880.0
const GRAVITY := 2350.0
const FALL_MAX := 1150.0
const DIVE := 2000.0 ## 망치 공중 공격으로 내리꽂는 속도
const DASH_SPEED := 2190.0
const DASH_TIME := 0.17 ## 거리는 약 DASH_SPEED × DASH_TIME × 0.78
const DASH_COOLDOWN := 1.0 ## 돌진을 시작한 때부터 다시 쓸 수 있을 때까지
const STAB_SPEED := 2100.0 ## 창 3타로 돌진하는 속도
const RUSH := 625.0 ## 창 스킬로 단번에 지나가는 거리
const CHARGE_SPEED := 125.0 ## 활시위를 당긴 채 걷는 속도
const CHARGE_MIN := 0.3 ## 이만큼(0~1) 당기기 전에 놓으면 보통 화살이 나간다
const SWAP_SAFE := 0.6 ## 싸움이 없는 곳에서 다시 바꿔 들 수 있을 때까지
const LINK_TIME := 1.6 ## 때린 뒤 이 안에 바꿔 들면 무기 연계가 된다
const LINK_HITS := 3 ## 연계에 필요한, 이어서 맞힌 수
const RUSH_FRAMES := 3 ## 그 거리를 지나는 데 걸리는 프레임(1초에 60)
const BODY := Vector2(39, 105)

var state := MOVE
var facing := 1
var control := true
var invincible := 0.0
var dash_wait := 0.0
var _combo := 0
var _combo_left := 0.0
var _air_jumps := 1
var _air_attacks := 1
var _coyote := 0.0
var _landing := 0.0
var _state_time := 0.0
var _drop := 0.0
var _fired := {} ## 이번 동작에서 이미 지난 사건
var _hits := {}
var _want := {attack = 0.0, jump = 0.0, dash = 0.0, skill = 0.0, swap = 0.0, potion = 0.0} ## 조금 일찍 누른 키를 기억해 둔다
var _flash := 0.0
var _glitter := 0.0
var _step := 0.0
var _beat := 0.0
var _safe := Vector2.ZERO ## 구덩이에 빠졌을 때 돌아올 자리
var _charge := -1.0 ## 활시위를 당긴 시간. 음수면 당기고 있지 않다
var _power := 0.0 ## 놓은 화살에 실린 힘(0이면 보통 화살)
var _light := ChargeArt.new()
var ammo := 0 ## 눈총에 남은 발
var _rest := 0.0 ## 눈총을 쏘지 않은 시간. 길어지면 저절로 장전한다
var _dashed := 0.0 ## 막 돌진을 마친 뒤 남은 시간
var _parry_left := 0.0 ## 권갑: 이 시간 안에 닿은 공격은 튕겨낸다
var _counter := false ## 튕겨낸 뒤 반격하는 중
var _lifted := false ## 어퍼컷이 맞았다
var _blinks := 0 ## 쌍단검 스킬: 남은 순간이동
var _cuts: Array[Vector2] = [] ## 그동안 벤 자리
var _visited := {}
var _rush := 0 ## 창 스킬로 지나가는 프레임이 몇 번 남았나
var _from := NAN ## 창으로 돌진을 시작한 x. 여기부터 지금 자리까지가 모두 판정이다

var _streak := 0 ## 지금 무기로 이어서 맞힌 수
var _streak_left := 0.0
var _prey: Mob ## 마지막으로 맞힌 적
var _echo := {} ## 바꿔 들기 전 무기의 기운 {from 무기, left 다음 번까지, step 몇 번째, foe 노리는 적}
var _closing := 0.0 ## 연계한 뒤 이 안에 공격하면 새 무기의 마지막 타가 바로 나간다

var led := 0.0 ## 조작을 막은 동안 연출이 걷게 하는 방향

@onready var rig: UnitRig = $Rig
@onready var parts: Node2D = $Rig/Parts


func _ready() -> void:
	add_to_group("player")
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://core/flash.gdshader")
	parts.material = mat
	for part: CanvasItem in parts.get_children():
		part.use_parent_material = true
	_light.position = Vector2(0, -73)
	_light.z_index = 3
	add_child(_light)
	rig.finished.connect(_on_finished)
	Game.damaged.connect(_on_struck)
	_face(1)


func _input(event: InputEvent) -> void:
	for what: String in _want:
		if event.is_action_pressed(what):
			_want[what] = 0.16


func hurt_rect() -> Rect2:
	var r := Rect2(position + Vector2(-BODY.x / 2, -BODY.y), BODY)
	if state == DASH and _info().has("parry"): # 돌진하기 전에 서 있던 자리까지 넓힌다. 뒤로 피한 공격도 튕겨낸다. 돌진하는 동안은 무적이라 손해가 없다
		r = r.merge(Rect2(Vector2(_from - BODY.x / 2, r.position.y), BODY)).grow_individual(34, 16, 34, 0)
	return r


## 창으로 돌진하는 중인가. 카메라가 더 바짝 따라간다
func rushing() -> bool:
	return state == ATTACK and (not is_nan(_from) or _blinks > 0 or _counter)


func center() -> Vector2:
	return position + Vector2(0, -BODY.y * 0.55)


func place(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	_safe = at
	_echo.clear()
	_streak = 0
	if rig.weapon != Game.weapon:
		equip(Game.weapon)
	rig.snap_springs()


## 철문 너머로 걸어 들어간다
func walk_out() -> void:
	set_physics_process(false)
	z_index = -2 # 바깥 풍경과 문짝 사이
	rig.play(&"run", 0.1)
	rig.player.speed_scale = 0.75
	var t := create_tween().set_parallel()
	t.tween_property(self, "modulate", Color(0.42, 0.16, 0.14), 0.75)
	t.tween_property(rig, "scale", rig.scale * 0.8, 0.75)
	t.tween_property(rig, "position", rig.position + Vector2(0, -8), 0.75)
	await t.finished


## walk_out과 연출로 바뀐 것을 되돌린다
func arrive() -> void:
	led = 0.0
	modulate = Color.WHITE
	z_index = 0
	if not is_physics_processing():
		set_physics_process(true)
		rig.scale /= 0.8
		rig.position += Vector2(0, 8)
		rig.play(&"idle", 0.0)


func revive() -> void:
	state = MOVE
	invincible = 1.0
	rig.play(&"idle", 0.0)


func _physics_process(delta: float) -> void:
	for what: String in _want:
		_want[what] = maxf(0.0, _want[what] - delta)
	invincible = maxf(0.0, invincible - delta)
	dash_wait = maxf(0.0, dash_wait - delta)
	_combo_left -= delta
	_dashed -= delta
	_streak_left -= delta
	if rig.current != &"swap":
		_closing -= delta
	if not _echo.is_empty():
		_run_echo(delta)
	_parry_left -= delta
	_rest += delta
	if ammo < _info().get("clip", 0) and _rest > 1.1 and state == MOVE:
		_reload()
	_coyote -= delta
	_drop -= delta
	_landing -= delta
	_state_time += delta
	set_collision_mask_value(2, _drop <= 0.0)
	if is_on_floor():
		_coyote = 0.09
		_air_jumps = 1
		_air_attacks = _info().get("air", 1)
	var move := Input.get_axis("left", "right") if control else led
	if _want.potion > 0.0 and state != DEAD and _take("potion"):
		_drink()
	if _want.swap > 0.0 and (state == MOVE or state == ATTACK and rig.current not in [&"skill", &"swap"]):
		_try_swap()
	match state:
		MOVE:
			_move(move, delta)
		ATTACK:
			_attack(move, delta)
		DASH:
			var dash: Array = _dash()
			velocity = Vector2(facing * dash[0] * (1.0 - 0.45 * _state_time / dash[1]), 0)
			_strike(&"dash") # 들이받는 판정이 있는 무기(망치, 쌍단검)만 맞는다
			if _state_time >= dash[1]:
				velocity.x = facing * SPEED
				_dashed = 0.24
				_enter(MOVE)
		HURT, DEAD:
			velocity.x = move_toward(velocity.x, 0, 1100 * delta)
			_fall(delta)
			if state == HURT and _state_time > 0.32:
				_enter(MOVE)
	var was_air := not is_on_floor()
	var speed := velocity.y
	move_and_slide()
	if was_air and is_on_floor() and state != DEAD:
		_land(speed)
	_keep_inside()
	_light.rate = charge_rate()
	_light.facing = facing
	_flash = maxf(0.0, _flash - delta * 7.0)
	(parts.material as ShaderMaterial).set_shader_parameter("flash", _flash)
	rig.dress(Game.level, Weapons.glow())
	rig.flash_gear(_flash)
	_glitter -= delta * Game.level * (3.0 if state == ATTACK else 1.0)
	if Game.level > 0 and _glitter <= 0.0 and state != DEAD: # 강화할수록 자주 반짝인다
		_glitter = 0.55
		Game.main.fx.twinkle(rig.gear_point(), Weapons.glow(), randf_range(0.6, 0.8 + 0.1 * Game.level))
	parts.modulate.a = 0.55 if invincible > 0.0 and state != DASH and state != DEAD and rig.current != &"swap" and not rushing() and fmod(invincible, 0.14) > 0.07 else 1.0


func _move(move: float, delta: float) -> void:
	velocity.x = move_toward(velocity.x, move * SPEED, (3400 if is_on_floor() else 2400) * delta)
	if move:
		_face(signi(int(signf(move))))
	_fall(delta)
	if _try_dash() or _try_jump():
		return
	if _start_skill():
		return
	if _take("attack"):
		_start_attack()
		return
	_animate(move, delta)


func _animate(move: float, delta: float) -> void:
	if not is_on_floor():
		if velocity.y > 60 and rig.current != &"fall":
			rig.play(&"fall", 0.12)
		elif velocity.y <= 60 and rig.current not in [&"jump", &"fall"]:
			rig.play(&"jump", 0.05)
		return
	if move or absf(velocity.x) > 60:
		var pace := absf(velocity.x) / (rig.run_speed * SIZE) * RUN_PACE
		if rig.current != &"run":
			rig.play(&"run", 0.07)
		rig.player.speed_scale = maxf(pace, 0.6)
		var beat := floorf(rig.time() / rig.player.current_animation_length * 2.0) # 발이 땅에 닿는 순간(한 바퀴에 두 번)
		if beat != _beat:
			_beat = beat
			Game.sfx("step", -14.0)
			Game.main.fx.puff(position - Vector2(facing * 14, 0), 0.22)
	else:
		rig.player.speed_scale = 1.0
		if rig.current != &"idle" and _landing <= 0.0:
			rig.play(&"idle", 0.12)


func _fall(delta: float) -> void:
	# 점프 키를 일찍 떼면 낮게 뛴다
	var heavy := 1.9 if velocity.y < -200 and state == MOVE and control and not Input.is_action_pressed("jump") else 1.0
	velocity.y = minf(velocity.y + GRAVITY * heavy * delta, FALL_MAX)


func _land(speed: float) -> void:
	Game.main.fx.puff(position, clampf(speed / 900, 0.35, 0.9))
	Game.sfx("land", -10.0)
	if state == ATTACK and rig.current == &"air_attack":
		if rig.event("dive") < INF: # 망치: 떨어진 힘 그대로 땅을 내려찍는다
			velocity = Vector2.ZERO
			_combo = -1
			_begin(&"air_slam", 0.0)
			return
		_enter(MOVE)
	if state == MOVE:
		_landing = 0.2
		rig.player.speed_scale = 1.0
		rig.play(&"land", 0.03)


func _try_jump() -> bool:
	if _want.jump <= 0.0:
		return false
	if control and Input.is_action_pressed("down") and is_on_floor() and _on_platform():
		_take("jump")
		_drop = 0.2
		position.y += 3
		return true
	if _coyote <= 0.0 and _air_jumps <= 0:
		return false
	_take("jump")
	if _coyote > 0.0:
		velocity.y = -JUMP
		Game.main.fx.puff(position, 0.5)
	else:
		_air_jumps -= 1
		velocity.y = -AIR_JUMP
		Game.main.fx.ring(position + Vector2(0, -8))
	_coyote = 0.0
	Game.sfx("jump", -6.0)
	_enter(MOVE)
	rig.play(&"jump", 0.03)
	rig.player.seek(0.06)
	return true


func _on_platform() -> bool:
	var q := PhysicsRayQueryParameters2D.create(position + Vector2(0, -4), position + Vector2(0, 10), 1)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## 돌진의 [빠르기, 시간]
func _dash() -> Array:
	return _info().get("dash", [DASH_SPEED, DASH_TIME])


func _try_dash() -> bool:
	if _want.dash <= 0.0 or dash_wait > 0.0:
		return false
	_take("dash")
	var move := Input.get_axis("left", "right") if control else 0.0
	if move:
		_face(signi(int(signf(move))))
	_enter(DASH)
	dash_wait = DASH_COOLDOWN
	invincible = maxf(invincible, _dash()[1] + 0.08) # 돌진하는 내내 무적
	_flash = 0.7
	_parry_left = _dash()[1] + 0.12 if _info().has("parry") else 0.0
	_hits.clear()
	_from = position.x
	rig.play(&"dash", 0.02, 0.265 / _dash()[1])
	if _info().hits.has("dash"):
		Game.sfx("swing_big" if _info().has("heavy") else "swing", -5.0)
	rig.player.seek(0.05)
	Game.main.fx.streaks(center(), facing)
	Game.main.fx.puff(position, 0.6)
	Game.sfx("dash", -4.0)
	if ammo < _info().get("clip", 0): # 눈총은 돌진하면서 장전한다
		_reload()
	return true


func _info() -> Dictionary:
	return Weapons.DATA[Game.weapon]


## 무기를 바꿔 든다. 동작 묶음이 통째로 바뀐다
func equip(id: String) -> void:
	rig.weapon = id
	ammo = _info().get("clip", 0)
	_parry_left = 0.0
	_combo = 0
	_combo_left = 0.0
	_streak = 0
	_closing = 0.0
	if state != DEAD:
		_enter(MOVE)
		rig.play(&"idle", 0.0)
	rig.snap_springs()


## 다른 무기로 바꿔 들면서 그 무기의 교체 스킬이 한 번 나간다
func _try_swap() -> void:
	if not _take("swap"):
		return
	var fx := Game.main.fx
	if Game.bag.size() < 2:
		fx.say(center() + Vector2(0, -90), "무기가 하나뿐이다", Color("cfd6ea"))
		Game.sfx("clang", -18.0)
		return
	if Game.swap_wait > 0.0:
		Game.sfx("clang", -18.0)
		return
	var old: String = Game.weapon if linked() else ""
	var prey: Mob = _prey if is_instance_valid(_prey) else null
	Game.hand = 1 - Game.hand
	Game.swap_wait = SWAP_SAFE if Game.main.room.safe else Game.SWAP_COOL
	var falling := velocity.y
	equip(Game.weapon)
	velocity.y = falling
	_combo_left = 0.0
	_begin(&"swap", 0.0)
	invincible = maxf(invincible, 0.4)
	_flash = 0.8
	fx.star(center(), 1.2, Weapons.glow())
	fx.ring(position + Vector2(0, -60))
	Game.sfx("swap", -2.0, 0.03)
	if old:
		_echo = {from = old, left = 0.2, step = 0, foe = prey}
		_closing = 0.7
		var tint := Color(Weapons.DATA[old].spark)
		fx.say(center() + Vector2(0, -190), "%s → %s" % [Weapons.LINK[old].name, _info().swap], tint.lerp(Color.WHITE, 0.25))
		fx.star(center(), 1.9, tint)
		fx.shock(center(), 1.3)
		Game.hitstop(0.07)
		Game.kick(Vector2(facing, 0), 0.5)
		Game.sfx("clang", -7.0, 0.02, 1.5)
	else:
		fx.say(center() + Vector2(0, -105), _info().swap, Weapons.glow().lerp(Color.WHITE, 0.4))
	Game.changed.emit()


## 지금 바꿔 들면 연계가 되는가
func linked() -> bool:
	return _streak >= LINK_HITS and _streak_left > 0.0


func _on_struck(m: Mob, _amount: float) -> void:
	if not _echo.is_empty(): # 앞 무기의 기운이 맞힌 것은 새 무기로 친 것이 아니다
		return
	_streak = _streak + 1 if _streak_left > 0.0 else 1
	_streak_left = LINK_TIME
	_prey = m


func _run_echo(delta: float) -> void:
	_echo.left -= delta
	if _echo.left > 0.0:
		return
	var link: Dictionary = Weapons.LINK[_echo.from]
	if not is_instance_valid(_echo.foe) or not _echo.foe.can_be_hit():
		_echo.foe = Bolt.nearest(center(), 760.0)
	_echo_step(link)
	_echo.step += 1
	_echo.left = link.gap
	if _echo.step >= link.steps:
		_echo.clear()


## 연계: 앞 무기의 기운이 노리던 적을 친다. 적이 없으면 바로 앞에 나간다
func _echo_step(link: Dictionary) -> void:
	var fx := Game.main.fx
	var foe: Mob = _echo.foe
	var at := foe.center() if foe else center() + Vector2(facing * 170, 0)
	var feet := foe.position if foe else position + Vector2(facing * 170, 0)
	var n: int = _echo.step
	var tint := Color(Weapons.DATA[_echo.from].spark)
	var blast := {damage = link.each, pierce = 99, life = 0.32, delay = 0.001, heavy = true, hits_wall = false}
	match _echo.from:
		"sword":
			var d := 1 if n % 2 else -1
			Bolt.fire("crescent", at + Vector2(-d * 210, 0), Vector2(d * 1500, 0), {damage = link.each, knock = Vector2(60, -160), pierce = 99, life = 0.32, size = 0.7, box = Vector2(110, 220), heavy = true, hits_wall = false})
			Game.sfx("slice", -3.0)
		"spear":
			for i in 3:
				_sprout("lance", feet.x + (i - 1) * 74, i * 0.05, feet.y, {damage = link.each, knock = Vector2(40, -620), life = 0.5, size = 1.1, box = Vector2(80, 230)}, true)
			Game.shake(0.4)
		"hammer":
			blast.merge({knock = Vector2(120, -520), size = 1.35, box = Vector2(230, 230)})
			Bolt.fire("blast", at, Vector2.ZERO, blast)
			fx.slam(feet)
			for m: Mob in get_tree().get_nodes_in_group("mobs"):
				if m.center().distance_to(at) < 220:
					m.daze = 0.6
			Game.shake(0.9)
			Game.sfx("slam", 0.0)
		"glove":
			blast.merge({knock = Vector2(50, -900), size = 0.95, box = Vector2(200, 230)})
			Bolt.fire("blast", at, Vector2.ZERO, blast)
			Bolt.fire("punch", feet + Vector2(0, -10), Vector2(0, -1000), {damage = 0.0, pierce = 0, life = 0.3, size = 1.5, box = Vector2.ZERO, hits_wall = false})
			fx.star(at, 1.5, tint)
			Game.kick(Vector2(0, -1), 0.9)
			Game.sfx("punch", 1.0, 0.05, 0.8)
		"dagger":
			var way := Vector2.from_angle(randf_range(-0.9, 0.9) + (PI if n % 2 else 0.0)) * 130
			fx.slit(at - way, at + way)
			if foe:
				foe.hit(link.each * Game.attack_rate() * randf_range(0.92, 1.08), Vector2(20 * facing, -60), false)
				Game.hitstop(0.02)
			Game.sfx("slice", -5.0, 0.1, 1.3)
		"gun":
			blast.merge({knock = Vector2(110, -260), size = 0.62, box = Vector2(230, 230)})
			Bolt.fire("blast", at + Vector2([-50, 45, 0][n], [20, -10, -50][n]), Vector2.ZERO, blast)
		"staff":
			for i in 5:
				var a := -PI / 2 + (i - 2) * 0.5
				Bolt.fire("mote", center() + Vector2.from_angle(a) * 60, Vector2.from_angle(a) * 420, {damage = link.each, homing = 9.0, life = 2.4, size = 0.75, box = Vector2(46, 46), hits_wall = false, delay = i * 0.04})
			Game.sfx("cast", -2.0)
		"bow":
			Bolt.fire("rain", Vector2(at.x + (n - 2.5) * 24 - facing * 100, feet.y - 640), Vector2(facing * 260, 1650), {damage = link.each, knock = Vector2(40, -90), pierce = 3, life = 0.5, box = Vector2(60, 70), hits_wall = false})
			if n % 2 == 0:
				Game.sfx("stab", -8.0, 0.1)


func _drink() -> void:
	var fx := Game.main.fx
	if not Game.drink():
		fx.say(center() + Vector2(0, -90), "물약이 없다" if Game.potions <= 0 else "체력이 가득하다", Color("cfd6ea"))
		Game.sfx("clang", -18.0)
		return
	Game.sfx("drink", -1.0, 0.03)
	fx.star(center(), 0.9, Color("b8ffd0"))
	fx.say(center() + Vector2(0, -90), "+%d" % int(Game.HEAL), Color("7dffa8"))
	for i in 10:
		fx.twinkle(center() + Vector2(randf_range(-34, 34), randf_range(-50, 50)), Color("7dffa8"), randf_range(0.8, 1.4), Vector2(0, -110))


func _reload() -> void:
	ammo = _info().clip
	Game.sfx("reload", -3.0)
	Game.main.fx.twinkle(rig.spot(Vector2(60, -40)), Color("ffd23a"), 1.3)


func _start_attack() -> void:
	var air := not is_on_floor()
	if _info().has("clip") and ammo <= 0:
		_combo = -1
		_begin(&"reload", 0.05)
		if not air:
			velocity.x = 0.0
		return
	var id: StringName = &"air_attack"
	if not air:
		var list: PackedStringArray = rig.combos[rig.weapon]
		_combo = (_combo + 1) % list.size() if _combo_left > 0.0 else 0
		if _info().has("clip") and _combo == list.size() - 1 and ammo < 2: # 두 발을 한꺼번에 쏠 만큼 남지 않았다
			_combo = 0
		if _dashed > 0.0 and _info().has("after_dash"): # 권갑: 돌진으로 파고들어 바로 어퍼컷
			_combo = list.find(_info().after_dash)
		if _closing > 0.0: # 연계한 뒤에는 마지막 타부터
			_closing = 0.0
			_combo = list.size() - 1
			Game.main.fx.star(rig.gear_point(), 0.9, Weapons.glow())
		id = list[_combo]
	elif _air_attacks <= 0 and velocity.y > 0:
		return
	else:
		_air_attacks -= 1
		velocity.y = minf(velocity.y, -140)
	_begin(id, 0.0 if _combo > 0 and not air else 0.04)
	var move := Input.get_axis("left", "right") if control else 0.0
	if not air and not (move and _info().has("walk")): # 땅에서는 그 자리에 멈춰 서서 때린다
		velocity.x = 0.0
	if not _info().has("clip"):
		Game.sfx("swing_big" if id == StringName(rig.combos[rig.weapon][-1]) or _info().has("heavy") else "swing", -5.0)


func _start_skill() -> bool:
	if _want.skill <= 0.0:
		return false
	_take("skill")
	if Game.skill_wait > 0.0:
		Game.sfx("clang", -18.0)
		return false
	Game.skill_wait = _info().cool
	_combo_left = 0.0
	_begin(&"skill", 0.03)
	velocity = Vector2(0, minf(velocity.y, 0.0))
	Game.sfx("charge", -10.0)
	Game.main.fx.ring(position + Vector2(0, -60))
	return true


func _begin(id: StringName, blend: float) -> void:
	var move := Input.get_axis("left", "right") if control else 0.0
	if move:
		_face(signi(int(signf(move))))
	_enter(ATTACK)
	_hits.clear()
	_fired.clear()
	_from = NAN
	_rush = 0
	_blinks = 0
	_lifted = false
	rig.play(id, blend, _info().speed)


## 이번 동작에서 그 시각을 막 지났으면 한 번만 참
func _passed(what: String) -> bool:
	if _fired.has(what) or rig.time() < rig.event(what):
		return false
	_fired[what] = true
	return true


func _attack(move: float, delta: float) -> void:
	var t := rig.time()
	var id := rig.current
	var air := id == &"air_attack"
	var skill := id == &"skill"
	var swap := id == &"swap"
	var fx := Game.main.fx
	if _charge >= 0.0:
		_draw_bow(move, delta)
		return
	if _info().has("charge") and not air and not skill and not swap and _power == 0.0 and not _fired.has("cast") and not _fired.has("tapped") and t >= rig.event("cast") - 0.02:
		if control and Input.is_action_pressed("attack"): # 쏘기 직전까지 누르고 있으면 당긴 채로 멈춘다
			_charge = 0.0
			rig.pace(0.001)
			rig.player.seek(rig.event("cast") - 0.015)
			return
		_fired["tapped"] = true
	if air:
		velocity.x = move_toward(velocity.x, move * SPEED, 2400 * delta)
	elif _info().has("walk") and not skill and not swap and is_on_floor():
		velocity.x = move_toward(velocity.x, move * CAST_SPEED, 3400 * delta)
		rig.walk = velocity.x * facing / SIZE * RUN_PACE
	else:
		velocity.x = move_toward(velocity.x, 0, 900 * delta)
	_fall(delta)
	if (skill or swap and Game.weapon != "bow") and not is_on_floor():
		velocity.y = minf(velocity.y, 60.0)
	if swap and Game.weapon == "sword" and t >= rig.event("hit_on") and t < rig.event("hit_off"): # 돌면서 나아간다
		velocity.x = facing * 450.0
	if swap and Game.weapon == "bow" and t >= 0.05 and not _fired.has("hop"):
		_fired["hop"] = true
		velocity = Vector2(-facing * 640.0, -560.0)
		position.y -= 2.0
		fx.puff(position, 0.9)
		Game.sfx("jump", -4.0)
	if t >= rig.event("dash_on") and t < rig.event("dash_off"): # 창: 찌르며 돌진
		if is_nan(_from):
			_from = position.x
			_rush = RUSH_FRAMES if skill else 0
			_step = 0.0
			fx.streaks(center(), facing)
		invincible = maxf(invincible, 0.12)
		if not skill:
			velocity = Vector2(facing * STAB_SPEED, 0)
		elif _rush > 0: # 거의 순간이동. 다 지나간 뒤에 길에 있던 적이 잇달아 베인다
			_rush -= 1
			velocity = Vector2(facing * RUSH / RUSH_FRAMES / delta, 0)
		else:
			if not _fired.has("rushed"):
				_fired["rushed"] = true
				fx.rush(Vector2(_from, position.y - 65), position.x + facing * 130)
				fx.puff(position, 1.0)
				Game.kick(Vector2(facing, 0), 0.8)
			velocity = Vector2(facing * 120.0, 0)
			if _step <= 0.0:
				_step = 0.06
				_hits.clear()
			_step -= delta
	if _blinks > 0:
		_blink_on(delta)
		return
	if _passed("load"):
		_reload()
	if t >= rig.event("flurry_on") and t < rig.event("flurry_off"): # 권갑 스킬: 정신없이 두들긴다
		if not _fired.has("flurry"):
			_fired["flurry"] = true
			_step = 0.0
		_step -= delta
		if swap: # 눈총 교체 스킬: 총구가 가리키는 쪽으로 쉬지 않고 쏜다
			velocity.x = 0.0
			if _step <= 0.0:
				_step += 0.066
				var tip := rig.spot(Vector2(330, -38))
				var toward := (rig.spot(Vector2(430, -38)) - tip).normalized()
				for i in 4 if Game.level >= 3 else 3:
					Bolt.fire("pellet", tip - toward * 90, toward.rotated(randf_range(-0.13, 0.13)) * randf_range(1450, 1800), {damage = 4.2, knock = Vector2(120, -70), pierce = 2, life = 0.36, size = 0.66, box = Vector2(42, 42), fade = 0.5})
				fx.muzzle(tip, toward, 0.9)
				Game.sfx("gun", -5.0, 0.08, 1.25)
				Game.shake(0.3)
		elif _step <= 0.0:
			velocity.x = facing * 55.0
			_step += 0.045
			_hits.clear()
			_strike(id)
			fx.thrust(position + Vector2(facing * 34, randf_range(-100, -36)), Vector2(facing, randf_range(-0.15, 0.15)), randf_range(120, 175))
			Game.sfx("swing", -10.0, 0.2, 1.3)
	if skill and Game.weapon == "glove" and t < rig.event("finish") + 0.1:
		invincible = maxf(invincible, 0.1)
	if _passed("finish"):
		_hits.clear()
		_strike(&"finish")
		fx.thrust(position + Vector2(facing * 20, -66), Vector2(facing, 0), 260.0)
		fx.star(position + Vector2(facing * 118, -66), 1.5, Color("ffe14a"))
		fx.shock(position + Vector2(facing * 118, -66), 1.2)
		Game.kick(Vector2(facing, 0), 1.0)
		Game.sfx("swing_big", 0.0)
		if Game.level >= 3: # 마지막 주먹이 그대로 날아간다
			Bolt.fire("punch", position + Vector2(facing * 110, -68), Vector2(facing * 1250, 0), {damage = 30.0, knock = Vector2(560, -300), pierce = 99, life = 0.7, size = 1.25, box = Vector2(110, 100), heavy = true})
	if _passed("launch"):
		Game.sfx("swing_big", -2.0)
		fx.ring(position + Vector2(facing * 60, -90))
	if skill and Game.weapon == "hammer" and t < rig.event("slam"):
		invincible = maxf(invincible, 0.1)
	if _passed("dash_on"):
		Game.sfx("dash", -3.0)
	if _passed("dive"):
		Game.sfx("swing_big", -1.0)
		fx.ring(center())
	if _fired.has("dive"):
		velocity = Vector2(0, DIVE)
		fx.plunge(position + Vector2(0, -128))
	elif air and rig.event("dive") < INF: # 치켜드는 동안은 공중에 잠깐 멈춘다
		velocity.y = clampf(velocity.y, -420.0, 20.0)
	if _passed("crash"):
		Game.hitstop(0.06)
		Game.shake(0.85)
		Game.sfx("slam", 0.0)
		Game.sfx("boom", -9.0)
		fx.slam(position + Vector2(facing * 115, 0))
		for i in 3:
			fx.puff(position + Vector2(facing * 60, 0), 1.2 + i * 0.9)
	for again: String in ["cast2", "cast3"]:
		if _passed(again):
			_cast(id)
	for again: String in ["rehit", "rehit2", "rehit3"]:
		if _passed(again):
			_hits.clear()
	for stab: String in ["thrust", "thrust2", "thrust3"]:
		if _passed(stab):
			fx.thrust(position + Vector2(facing * 34, -65), Vector2(facing, 0.75 if air and Game.weapon == "spear" else 0.0), _info().get("stab", 261.0))
			if stab != "thrust":
				Game.sfx("swing", -6.0)
	var contact := rig.event("contact") # 무기가 실제로 닿는 순간. 따로 없으면 hit_on부터 맞는다
	if t >= (contact if contact < INF else rig.event("hit_on")) and t < rig.event("hit_off") + 0.02 and (is_nan(_from) or not skill or _fired.has("rushed")):
		_strike(id)
	if _passed("thud"):
		fx.puff(position + Vector2(facing * 95, 0), 1.2)
		if _info().has("heavy"):
			fx.slam(position + Vector2(facing * 115, 0))
			Game.shake(0.45)
			Game.sfx("slam", -5.0)
	if _passed("slam"):
		_hits.clear()
		_strike(&"swap_slam" if swap else &"slam")
		fx.slam(position + Vector2(facing * 95, 0))
		Game.shake(0.95 if _info().has("heavy") or swap else 0.45)
		Game.sfx("slam", -1.0 if _info().has("heavy") else -3.0)
	if _passed("cast"):
		_cast(id)
	if _passed("dash_off"):
		velocity.x = facing * 300.0
		if skill: # 돌진이 끝나는 자리에서 터진다
			velocity.x = facing * 120.0
			_hits.clear()
			_strike(id, 1.8)
			if Game.level >= 3: # 지나온 길이 처음부터 차례로 한 번 더 터진다
				for i in int(absf(position.x - _from) / 125.0) + 1:
					Bolt.fire("blast", Vector2(_from + facing * (40 + i * 125), position.y - 62), Vector2.ZERO, {damage = 20.0, knock = Vector2(80, -330), pierce = 99, life = 0.3, size = 0.62, box = Vector2(190, 210), delay = 0.1 + i * 0.045, heavy = true, hits_wall = false})
			fx.star(position + Vector2(facing * 150, -95), 1.3, Color("bff3ff"))
	var open := not skill and not swap or t >= rig.event("cancel")
	if _info().has("heavy"): # 망치: 다 내려찍은 뒤의 빈틈은 돌진으로 끊는다
		open = t >= rig.event("hit_off") + 0.03 or not skill and not swap and t < rig.event("hit_on") * 0.6
	if open and _try_dash():
		return
	if t >= rig.event("cancel"):
		_combo_left = 0.4
		if _want.jump > 0.0 and _try_jump():
			return
		if _start_skill():
			return
		if _lifted and not _facing_boss() and _take("attack"): # 띄운 적을 따라 뛰어올라 두들긴다. 군단장과 보스는 뜨지 않으니 땅에서 잇는다
			_air_attacks = _info().air - 1
			_coyote = 0.0
			velocity.y = -900.0
			position.y -= 2.0
			fx.puff(position, 0.7)
			_begin(&"air_attack", 0.02)
			velocity.x = facing * 90.0
			return
		if _take("attack"):
			_start_attack()
		elif move and not air:
			_enter(MOVE)


## 군단장이나 보스와 싸우는 중인가
func _facing_boss() -> bool:
	return get_tree().get_nodes_in_group("mobs").any(func(m: Mob) -> bool: return m is Boss)


## 활시위를 얼마나 당겼나(0~1). 당기고 있지 않으면 -1
func charge_rate() -> float:
	return minf(_charge / _info().charge, 1.0) if _charge >= 0.0 else -1.0


## 활: 누르고 있는 동안. 천천히 걸을 수 있고, 돌진하면 그만둔다
func _draw_bow(move: float, delta: float) -> void:
	if move:
		_face(signi(int(signf(move))))
	velocity.x = move_toward(velocity.x, move * CHARGE_SPEED, 3400 * delta)
	rig.walk = velocity.x * facing / SIZE * RUN_PACE if is_on_floor() else 0.0
	_fall(delta)
	if _try_dash():
		return
	var before := charge_rate()
	_charge += delta
	var now := charge_rate()
	if before < CHARGE_MIN and now >= CHARGE_MIN: # 더 깊이 당긴 자세로
		rig.hold(&"attack3", rig.events["bow/attack3"].cast - 0.015)
		_combo = 2
		Game.sfx("charge", -9.0)
	if before < 1.0 and now >= 1.0:
		_flash = 0.55
		Game.main.fx.star(position + Vector2(facing * 82, -73), 0.7, Color("ffd23a"))
		Game.sfx("clang", -7.0, 0.02, 1.5)
	if control and Input.is_action_pressed("attack"):
		return
	_power = now if now >= CHARGE_MIN else 0.0
	_charge = -1.0
	_fired["tapped"] = true
	rig.walk = 0.0
	rig.pace(_info().speed)


## 앞에 있는 적 가운데 가장 가까운 것
func _front_foe(reach: float) -> Mob:
	var best: Mob = null
	for m: Mob in get_tree().get_nodes_in_group("mobs"):
		var to := m.position - position
		if m.can_be_hit() and to.x * facing > -30 and absf(to.x) < reach and absf(to.y) < 380:
			reach = absf(to.x)
			best = m
	return best


## 앞에 적이 있으면 그쪽으로 살짝 고쳐 겨눈다
func _aim(from: Vector2, angle: float, loose := 0.5) -> Vector2:
	var best := loose
	var out := angle
	for m: Mob in get_tree().get_nodes_in_group("mobs"):
		var to := m.center() - from
		if to.x * facing <= 20 or to.length() > 820:
			continue
		var a := Vector2(to.x * facing, to.y).angle()
		if absf(a - angle) < best:
			best = absf(a - angle)
			out = a
	var v := Vector2.from_angle(out)
	return Vector2(v.x * facing, v.y)


## 투사체와 스킬. strong = 3단계 이상 강화하면 스킬이 커진다
func _cast(id: StringName) -> void:
	var strong := Game.level >= 3
	if id == &"swap":
		_cast_swap(strong)
		return
	match Game.weapon:
		"gun":
			match id:
				&"attack1", &"attack2":
					ammo -= 1
					_shoot(6, 0.0, 0.17, 230.0)
				&"attack3":
					ammo = maxi(ammo - 2, 0)
					_shoot(12, 0.0, 0.3, 390.0)
				&"air_attack": # 아래로 쏜 힘으로 몸이 떠오른다. 이어 쏠수록 덜 뜬다
					ammo -= 1
					_shoot(6, 0.95, 0.2, 190.0)
					velocity.y = -[260.0, 380.0, 520.0, 680.0][clampi(_air_attacks, 0, 3)]
				&"skill":
					var tip := rig.spot(Vector2(330, -38))
					Bolt.fire("ball", tip, _aim(tip, -0.05, 0.4) * 1150, {damage = 12.0, gravity = 420.0, size = 0.8, box = Vector2(80, 80), life = 0.85, boom = 62.0, split = 4 if strong else 0})
					Game.main.fx.muzzle(tip, Vector2(facing, 0), 2.0)
					velocity.x = -facing * 520.0
					Game.sfx("gun", 3.0, 0.03, 0.62)
					Game.sfx("boom", -10.0)
					Game.kick(Vector2(-facing, 0), 1.0)
					Game.shake(0.7)
		"dagger":
			_blinks = 5
			_step = 0.0
			_cuts.clear()
			_visited.clear()
		"sword":
			for i in 2 if strong else 1:
				Bolt.fire("crescent", position + Vector2(facing * 70, -100), Vector2(facing * 900, 0), {damage = 42.0, knock = Vector2(320, -160), pierce = 99, life = 0.75, size = 0.9 if strong else 0.75, box = Vector2(110, 250), heavy = true, hits_wall = false, delay = i * 0.16})
			Game.shake(0.4)
			Game.sfx("swing_big", 0.0)
		"hammer":
			for d: int in [-1, 1]:
				for i in 3 if strong else 2:
					Bolt.fire("shock", position + Vector2(d * (60 + i * 46), 0), Vector2(d * (560 - i * 60), 0), {damage = 22.0, knock = Vector2(300, -360), pierce = 99, life = 0.85, size = 1.25 - i * 0.22, box = Vector2(80, 90), heavy = true})
			Game.shake(1.0)
			Game.sfx("boom", -4.0)
		"staff":
			var tip := position + Vector2(facing * 105, -100)
			Game.sfx("cast", -4.0)
			match id:
				&"attack1":
					Bolt.fire("bolt", tip, _aim(tip, 0.0) * 820, {damage = 8.0, size = 0.62, box = Vector2(56, 50)})
				&"attack2":
					var foe := _front_foe(800.0)
					for i in 3: # 겨눈 적의 발밑에서 가운데, 뒤, 앞 순서로 솟는다. 적이 없으면 바로 앞에서
						if foe:
							_pillar(foe.position.x + facing * [0, 62, -62][i], i * 0.08, foe.position.y)
						else:
							_pillar(position.x + facing * (95 + i * 85), i * 0.08, position.y)
				&"attack3":
					for i in 3:
						Bolt.fire("bolt", tip, _aim(tip, 0.0).rotated((i - 1) * 0.2) * 860, {damage = 7.2, size = 0.7, box = Vector2(56, 50), homing = 2.0})
				&"air_attack":
					Bolt.fire("bolt", position + Vector2(facing * 94, -51), _aim(tip, 0.45, 0.8) * 820, {damage = 9.0, size = 0.62, box = Vector2(56, 50)})
				&"skill":
					var n := 11 if strong else 7
					for i in n:
						var a := -PI / 2 + (i - (n - 1) / 2.0) * 0.36
						Bolt.fire("mote", position + Vector2(0, -190) + Vector2.from_angle(a) * 46, Vector2.from_angle(a) * 330, {damage = 13.0, homing = 7.0, life = 3.2, size = 0.75, box = Vector2(46, 46), hits_wall = false, delay = i * 0.035})
					Game.shake(0.3)
		"bow":
			var tip := position + Vector2(facing * 56, -92)
			if _power > 0.0: # 당겼다 놓은 화살: 곧게, 빠르게, 모두 꿰뚫는다
				var u := inverse_lerp(CHARGE_MIN, 1.0, _power)
				tip.y = position.y - 73
				Bolt.fire("charged", tip, _aim(tip, 0.0, 0.3) * lerpf(2500, 3300, u), {damage = lerpf(20, 58, u), knock = Vector2(lerpf(240, 460, u), -170), pierce = 99, life = 0.9, size = lerpf(1.1, 1.6, u), box = Vector2(60, 30), heavy = true})
				velocity.x = -facing * lerpf(140, 330, u)
				Game.sfx("swing_big", -2.0)
				Game.sfx("stab", -4.0, 0.05, 0.8)
				Game.kick(Vector2(-facing, 0), 0.3 + 0.5 * u)
				Game.shake(0.2 + 0.25 * u)
				Game.main.fx.ring(tip)
				_power = 0.0
				return
			Game.sfx("swing", -2.0, 0.15)
			match id:
				&"attack1", &"attack2":
					Bolt.fire("arrow", tip, _aim(tip, 0.0, 0.35) * 1500, {damage = 10.0, knock = Vector2(150, -60), pierce = 2, life = 0.85, box = Vector2(60, 26)})
				&"attack3":
					for i in 3:
						Bolt.fire("arrow", tip, _aim(tip, 0.0, 0.35).rotated((i - 1) * 0.14) * 1600, {damage = 10.5, knock = Vector2(300, -140), pierce = 3, life = 0.85, box = Vector2(60, 28)})
					velocity.x = -facing * 240
				&"air_attack":
					Bolt.fire("arrow", tip, _aim(tip, 0.4, 0.8) * 1500, {damage = 9.0, pierce = 2, life = 0.85, box = Vector2(60, 28)})
				&"skill":
					Bolt.fire("arrow", tip + Vector2(0, -60), Vector2(facing * 500, -1500), {damage = 0.0, pierce = 0, life = 0.45, size = 1.4, hits_wall = false, box = Vector2.ZERO})
					var foe := Bolt.nearest(position + Vector2(facing * 260, -60), 720)
					var spot := foe.position if foe else position + Vector2(facing * 330, 0)
					for i in 16 if strong else 10:
						Bolt.fire("rain", Vector2(spot.x + randf_range(-170, 170) - facing * 130, spot.y - 760), Vector2(facing * 260, 1550), {damage = 13.0, knock = Vector2(60, -120), pierce = 3, life = 0.62, box = Vector2(40, 60), hits_wall = false, delay = 0.32 + i * 0.05})


## 교체 스킬에서 날아가는 것
func _cast_swap(strong: bool) -> void:
	var fx := Game.main.fx
	match Game.weapon:
		"sword":
			for d: int in [-1, 1]:
				for i in 2 if strong else 1:
					Bolt.fire("crescent", position + Vector2(d * 70, -100), Vector2(d * 950, 0), {damage = 26.0, knock = Vector2(320, -200), pierce = 99, life = 0.7, size = 0.85, box = Vector2(110, 250), heavy = true, hits_wall = false, delay = i * 0.15})
			Game.sfx("swing_big", 0.0)
		"spear":
			for i in 7 if strong else 5:
				for d: int in [1, -1]:
					_sprout("lance", position.x + d * (130 + i * 92) + (facing * 60 if d == facing else 0), i * 0.05, position.y, {damage = 46.0, knock = Vector2(90, -520), life = 0.5, size = 1.0, box = Vector2(92, 230)})
			Game.shake(0.6)
			Game.sfx("boom", -9.0)
		"hammer":
			Bolt.fire("ball", position + Vector2(facing * 120, -150), Vector2(facing * 760, -520), {damage = 24.0, knock = Vector2(420, -380), gravity = 1700.0, pierce = 99, life = 3.0, size = 1.05, box = Vector2(110, 110), heavy = true, boom = 44.0, bounce = 4 if strong else 3})
			Game.kick(Vector2(facing, -0.6), 1.0)
			Game.sfx("swing_big", 0.0)
			Game.sfx("hit_big", -3.0)
		"staff":
			var n := 7 if strong else 6
			for i in n:
				Bolt.fire("guard", center(), Vector2.ZERO, {damage = 10.5, knock = Vector2(170, -120), pierce = 999, life = 5.0, size = 0.8, box = Vector2(62, 62), hits_wall = false, orbit = TAU * i / n})
			Game.shake(0.4)
			Game.sfx("cast", 0.0)
			fx.shock(center(), 1.5)
		"bow":
			var tip := position + Vector2(facing * 56, -88)
			var n := 7 if strong else 5
			var toward := _aim(tip, 0.32, 0.8)
			for i in n:
				Bolt.fire("arrow", tip, toward.rotated((i - (n - 1) / 2.0) * 0.11) * 1700, {damage = 9.5, knock = Vector2(220, -120), pierce = 4, life = 0.8, box = Vector2(60, 28)})
			velocity.x -= facing * 90.0
			velocity.y = minf(velocity.y, -170.0)
			Game.sfx("swing", 0.0, 0.1)
			Game.kick(Vector2(-facing, 0), 0.35)
		"glove":
			_lifted = true
			for d: int in [-1, 1]:
				for i in 3 if strong else 2:
					Bolt.fire("shock", position + Vector2(d * (120 + i * 50), 0), Vector2(d * (640 - i * 70), 0), {damage = 20.0, knock = Vector2(80, -760), pierce = 99, life = 0.7, size = 1.1 - i * 0.2, box = Vector2(80, 90), heavy = true})
			Game.kick(Vector2(0, 1), 1.0)
			Game.sfx("boom", -5.0)
		"dagger":
			var n := 14 if strong else 10
			for i in n:
				Bolt.fire("knife", center(), Vector2.from_angle(TAU * i / n) * 1250, {damage = 7.5, knock = Vector2(60, -90), pierce = 99, life = 1.6, size = 0.9, box = Vector2(70, 56), hits_wall = false, back_at = 0.3})
			Game.sfx("swing_big", -2.0, 0.05, 1.3)
			fx.shock(center(), 1.0)


## 눈총 한 방. n개의 눈알이 퍼져 나가고, 가까울수록 아프다
func _shoot(n: int, angle: float, wide: float, kick: float) -> void:
	var tip := rig.spot(Vector2(330, -38))
	var from := tip - Vector2(facing * 95, 0) if is_on_floor() else tip # 바싹 붙은 적도 겨누도록 몸 쪽에서 쏜다
	var toward := _aim(from, angle, 0.6)
	for i in n:
		var a := (i / (n - 1.0) - 0.5) * 2.0 * wide + randf_range(-0.03, 0.03)
		Bolt.fire("pellet", from, toward.rotated(a) * randf_range(1450, 1750), {damage = 4.2, knock = Vector2(170 + kick * 0.4, -90), pierce = 2, life = 0.27, size = 0.62, box = Vector2(40, 40), fade = 0.35, heavy = n > 8})
	var fx := Game.main.fx
	fx.muzzle(tip, toward, 1.0 if n < 9 else 1.6)
	velocity.x = -facing * kick
	_rest = 0.0
	Game.sfx("gun", -1.0 if n < 9 else 2.0, 0.05, 1.0 if n < 9 else 0.82)
	Game.kick(-toward, 0.5 if n < 9 else 1.0)
	Game.shake(0.32 if n < 9 else 0.6)


## 쌍단검 스킬: 잠깐씩 멈췄다가 다음 적의 등 뒤로 옮겨 가며 벤다
func _blink_on(delta: float) -> void:
	velocity = Vector2.ZERO
	invincible = maxf(invincible, 0.25)
	_step -= delta
	if _step > 0.0:
		return
	_step = 0.075
	_blinks -= 1
	var fx := Game.main.fx
	var old := center()
	var foe := _next_foe()
	if foe:
		var seen: int = _visited.get(foe, 0)
		_visited[foe] = seen + 1
		var side := -foe.facing if seen % 2 == 0 else foe.facing # 처음에는 등 뒤, 또 오면 앞뒤를 번갈아
		for d: int in [side, -side]:
			var to := foe.position + Vector2(d * 64, -2)
			if not test_move(Transform2D(0, to), Vector2(0, -2)) and to.x > 150 and to.x < Game.main.room.width() - 150:
				position = to
				break
		_face(signi(int(signf(foe.position.x - position.x))))
		var from_behind := facing == foe.facing
		foe.hit(14.0 * (_info().back if from_behind else 1.0) * Game.attack_rate() * randf_range(0.92, 1.08), Vector2(facing * 30, -40), false)
		_cuts.append(foe.center())
		struck.emit(foe.hurt_rect())
		Game.hitstop(0.045)
	else: # 벨 적이 없으면 앞으로 짧게 뛴다
		var step := Vector2(facing * 95, 0)
		if not test_move(transform, step) and not _cliff_at(position + step):
			position += step
		_cuts.append(center() + Vector2(facing * 40, 0))
	fx.slit(old, center())
	fx.streaks(center(), facing)
	Game.sfx("swing", -4.0, 0.1, 1.35)
	if _blinks > 0:
		return
	if _cliff_at(position): # 발밑이 구덩이면 시작한 곳으로 돌아온다
		position = _safe
	Game.kick(Vector2(facing, 0), 0.7)
	if Game.level >= 3:
		for i in _cuts.size():
			Bolt.fire("blast", _cuts[i], Vector2.ZERO, {damage = 10.0, knock = Vector2(80, -330), pierce = 99, life = 0.3, size = 0.62, box = Vector2(170, 180), delay = 0.22 + i * 0.03, heavy = true, hits_wall = false})


func _next_foe() -> Mob:
	var best: Mob = null
	var least := INF
	for m: Mob in get_tree().get_nodes_in_group("mobs"):
		var to := m.position - position
		if not m.can_be_hit() or absf(to.x) > 620 or absf(to.y) > 300:
			continue
		var far: float = to.length() + 2000.0 * _visited.get(m, 0) # 아직 베지 않은 적부터
		if far < least:
			least = far
			best = m
	return best


func _cliff_at(at: Vector2) -> bool:
	return get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(at + Vector2(0, -20), at + Vector2(0, 420), 3)).is_empty()


func _pillar(x: float, wait: float, feet: float) -> void:
	_sprout("pillar", x, wait, feet, {damage = 8.6, knock = Vector2(60, -340), life = 0.42, size = 0.72, box = Vector2(84, 210)}, _front_foe(800.0) != null)


## 땅에서 솟는 것. 그 자리에 땅이 없으면 나오지 않는다(floating이면 허공에서라도)
func _sprout(what: String, x: float, wait: float, feet: float, set_up: Dictionary, floating := false) -> void:
	var ray := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x, feet - 60), Vector2(x, feet + 150), 3))
	var at := Vector2(x, feet + 16) # 땅이 멀면(높이 나는 적) 허공에서 솟는다
	if ray:
		if ray.normal.y > -0.5:
			return
		at = ray.position
	if ray or floating:
		set_up.merge({pierce = 9, delay = wait, heavy = true})
		Bolt.fire(what, at, Vector2.ZERO, set_up)


func _strike(id: StringName, times := 1.0) -> void:
	if _counter and id == &"attack4":
		id = &"counter"
	var table: Dictionary = _info().hits
	if not table.has(id):
		return
	var h: Array = table[id]
	var r: Rect2 = h[0]
	if not is_nan(_from): # 창으로 돌진하면 지나온 길까지 닿는다
		r = r.grow_side(SIDE_LEFT, absf(position.x - _from))
	if facing < 0:
		r.position.x = -r.end.x
	r.position += position
	struck.emit(r)
	var landed := false
	var heavy: bool = h.size() > 5 and h[5]
	for m: Mob in get_tree().get_nodes_in_group("mobs"):
		if _hits.has(m) or not m.can_be_hit() or not r.intersects(m.hurt_rect()):
			continue
		_hits[m] = true
		landed = true
		var knock: Vector2 = h[2]
		var behind := 1.0
		if _info().has("back") and (m.position.x - position.x) * m.facing > 0.0 and id != &"dash": # 등 뒤를 노렸다
			behind = _info().back
			Game.main.fx.star(m.center(), 0.6, Color("e0a8ff"))
		if id == &"dash" and Game.weapon == "dagger": # 뚫고 지나간 적은 잠깐 어지러워서 바로 돌아서지 못한다
			m.daze = 0.4
		if id in [&"attack4", &"counter"] and Game.weapon == "glove":
			_lifted = true
		m.hit(h[1] * times * behind * Game.attack_rate() * randf_range(0.92, 1.08), Vector2(knock.x * facing, knock.y), heavy)
	for s: Shot in get_tree().get_nodes_in_group("shots"):
		if s.can_cut and r.has_point(s.position):
			s.pop()
			Game.hitstop(0.03)
	if landed:
		Game.hitstop(h[3])
		Game.shake(h[4])
		if rig.current == &"air_attack" and not _fired.has("dive") and (_air_attacks > 0 or not _info().has("air")):
			velocity.y = minf(velocity.y, -260)


## 권갑으로 돌진하다 공격이 닿았다. by(몹이나 탄환)를 튕겨내고, 때리려던 적에게 붙어 바로 어퍼컷을 꽂는다
func _parry(by: Node2D) -> void:
	_parry_left = 0.0
	var fx := Game.main.fx
	var shot := by as Shot
	var foe: Mob = shot.thrower() if shot else by as Mob
	if foe and (not foe.can_be_hit() or not shot and foe.kind == "bomb"): # 폭발은 튕겨내도 때릴 몸이 남지 않는다
		foe = null
	var side := facing
	if foe:
		side = 1 if foe.center().x > position.x else -1
	elif shot and shot.velocity.x:
		side = -signi(int(signf(shot.velocity.x)))
	var at := shot.position if shot else center() + Vector2(side * 34, -6)
	if shot:
		shot.turn_back(foe, side)
	var old := center()
	if foe and _close_in(foe):
		foe.parried()
		side = 1 if foe.center().x > position.x else -1
	if old.distance_to(center()) > 70:
		fx.slit(old, center())
	_begin(&"attack4", 0.0)
	_counter = true
	_face(side)
	_combo = Array(rig.combos[rig.weapon]).find("attack4")
	_dashed = 0.0
	velocity = Vector2.ZERO
	invincible = maxf(invincible, 0.65)
	rig.player.seek(maxf(rig.event("hit_on") - 0.03, 0.0), true) # 웅크리는 동작을 건너뛰고 바로 친다
	_flash = 0.4
	fx.star(at, 1.3, Color("ffe14a"))
	fx.shock(at, 1.1)
	fx.burst(at, Color("fff3a8"), 14, Vector2(side, -0.4))
	fx.say(old + Vector2(0, -95), "튕겨내기!", Color("ffe14a"))
	Game.sfx("parry", 3.0, 0.03)
	Game.hitstop(0.14)
	Game.slow(0.2, 0.4)
	Game.kick(Vector2(-side, 0), 0.9)


## 반격할 적의 바로 앞으로 옮겨 간다. 갈 수 없는 자리면 그대로 있고, 주먹이 닿는 거리인지 돌려준다
func _close_in(foe: Mob) -> bool:
	var goal := foe.center()
	var away := goal - center()
	var touching := absf(away.x) < foe.hurt_rect().size.x / 2 + 110 and absf(away.y) < 120
	if absf(away.x) > 700 or absf(away.y) > 320:
		return false
	if not get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(center(), goal, 1)).is_empty():
		return touching
	var side := -1.0 if away.x > 0 else 1.0
	for d: float in [side, -side]:
		var to := Vector2(goal.x + d * (foe.hurt_rect().size.x / 2 + 32), foe.position.y - 2)
		if not test_move(Transform2D(0, to), Vector2(0, -2)) and to.x > 150 and to.x < Game.main.room.width() - 150 and not _cliff_at(to):
			position = to
			return true
	return touching


## 맞음. by는 때린 몹이나 탄환(구덩이와 웅덩이는 없음). 돌려주는 값: 실제로 맞았거나 튕겨냈는지
func hurt(damage: float, from_x: float, by: Node2D = null) -> bool:
	if _parry_left > 0.0 and by and control and state in [MOVE, DASH, ATTACK] and rig.current != &"skill" and _info().has("parry"):
		_parry(by)
		return true
	if invincible > 0.0 or state == DEAD or not control:
		return false
	damage = roundf(damage * Game.harm())
	Game.add_hp(-damage)
	_flash = 1.0
	_face(1 if from_x > position.x else -1)
	velocity = Vector2(-facing * 330, -280)
	invincible = 0.9
	Game.hitstop(0.09)
	Game.shake(0.5)
	Game.sfx("hurt", -2.0)
	Game.main.fx.burst(center(), Color("ff3d5a"), 9)
	Game.main.fx.number(center() + Vector2(0, -60), damage, Color("ff6a6a"))
	if Game.hp <= 0.0 and Game.grown("revive") > 0 and not Game.revived:
		Game.revived = true
		Game.add_hp(30.0)
		invincible = 2.2
		_enter(HURT)
		rig.play(&"hurt", 0.02)
		Game.main.fx.star(center(), 2.2, Color("8ff0ff"))
		Game.main.fx.shock(center(), 2.0)
		Game.main.fx.say(center() + Vector2(0, -110), "예비 전원 가동!", Color("8ff0ff"))
		Game.sfx("heal", 0.0)
		Game.slow(0.6, 0.3)
	elif Game.hp <= 0.0:
		_enter(DEAD)
		rig.play(&"down", 0.05)
		died.emit()
	else:
		_enter(HURT)
		rig.play(&"hurt", 0.02)
	return true


func _keep_inside() -> void:
	if is_on_floor() and state != HURT and Game.main.room.firm(position):
		_safe = position
	if position.y > Game.main.room.bottom() + 160: # 구덩이에 빠지면 구멍 바깥, 마지막으로 든든히 딛던 땅으로
		place(_safe + Vector2(0, -10))
		Game.main.fx.puff(_safe, 0.9)
		if state != DEAD:
			invincible = 0.0
			hurt(8, position.x + facing)
			velocity = Vector2(0, -260) # 옆으로 튕기면 다시 빠질 수 있으니 제자리에서 튀어 오른다


func _enter(next: int) -> void:
	_blinks = 0
	_counter = false
	rig.walk = 0.0
	_charge = -1.0
	_power = 0.0
	state = next
	_state_time = 0.0
	rig.player.speed_scale = 1.0


func _take(what: String) -> bool:
	if _want[what] <= 0.0 or not control:
		return false
	_want[what] = 0.0
	return true


func _face(d: int) -> void:
	if d and d != facing or rig.scale.x == 1.0:
		facing = d
		rig.scale = Vector2(-d * SIZE, SIZE)
		rig.snap_springs()


func _on_finished(_id: StringName) -> void:
	if state == ATTACK:
		_enter(MOVE)
