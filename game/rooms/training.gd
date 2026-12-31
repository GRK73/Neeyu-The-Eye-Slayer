class_name Training
extends Node2D
## 처음 켰을 때 거치는 훈련장. 조작을 하나씩 해 보면 다음 단계로 넘어가고, 구역 끝의 격벽이 열린다.
## 마치면 문이 열려 준비 장소로 간다. 준비 장소의 훈련장 문으로 다시 올 수 있고, Esc 멈춤 화면에서 건너뛸 수 있다.

## 단계 [이름, 누를 키(키가 아닌 것은 그대로 쓴다), 할 일, 몇 번, 가리킬 곳(칸)]
const STEPS := [
	["이동", ["left", "right"], "오른쪽 화살표까지 걸어가 보자", 1, Vector2(11, 17)],
	["점프", ["jump"], "턱 위로 뛰어오르자", 1, Vector2(15.5, 15)],
	["2단 점프", ["jump", "jump"], "공중에서 한 번 더 뛰면 높은 곳도 오른다", 1, Vector2(24, 11)],
	["내려가기", ["down", "+", "jump"], "나무 발판에서는 아래로 내려갈 수 있다", 1, Vector2(31, 11)],
	["돌진", ["dash"], "재빨리 나아간다. 그동안은 다치지 않는다", 2, Vector2.ZERO],
	["붉은 자리", ["dash"], "붉은 자리가 다 차오르면 공격이 온다. 그 순간 앞으로 돌진!", 2, Vector2.ZERO],
	["공격", ["attack", "attack", "attack"], "이어서 누르면 3타까지 나간다. 3타를 맞히자", 2, Vector2(56.5, 17)],
	["스킬", ["skill"], "무기마다 다르다. 쓰고 나면 다시 찰 때까지 기다린다", 1, Vector2(56.5, 17)],
	["새 무기", ["interact"], "받침대로 가서 망치를 집자. 무기는 두 개까지 든다", 1, Vector2(67.5, 15.4)],
	["무기 교체", ["swap"], "바꿔 드는 순간 교체 스킬이 함께 나간다", 1, Vector2(71.5, 17)],
	["연계", ["attack", "attack", "attack", "→", "swap"], "세 번 넘게 맞히고 바로 바꾸면 두 무기의 힘이 겹친다", 1, Vector2(71.5, 17)],
	["물약", ["potion"], "다쳤을 때 마시면 체력이 찬다", 1, Vector2(78, 17)],
	["실전 연습", ["attack", "skill", "dash", "swap"], "배운 것을 모두 써서 눈까리들을 쓰러뜨리자", 5, Vector2.ZERO],
]
const OPENS := {5: 0, 7: 1, 10: 2} ## 이 단계를 마치면 열리는 격벽
const WAVES := [[["basic", 88], ["basic", 92]], [["basic", 86], ["guard", 91], ["bat", 89]]]
const FLOOR := 17 * 64.0
const LEFT := 29.0 * 64 ## 붉은 자리 연습 구역의 왼쪽 끝

@export var gates: PackedVector2Array = [] ## 격벽의 발밑

var step := 0
var count := 0
var _begun := false ## 이 단계의 준비를 마쳤다
var _rest := 0.0 ## 단계를 마치고 다음으로 넘어가기까지
var _clock := 0.0
var _pop := 1.0 ## 새 단계가 나타난 뒤 흐른 시간
var _was := &"" ## 바로 앞 순간의 동작
var _dashing := false
var _struck := 9.0 ## 스킬을 쓴 뒤 흐른 시간
var _last := 9.0 ## 마지막으로 센 뒤 흐른 시간
var _shot: Danger
var _shot_hp := 0.0
var _through := false ## 쏘는 순간 붉은 자리 안에서 돌진하고 있었다
var _gap := 1.0 ## 다음 붉은 자리까지
var _wave := 0
var _potion: Pickup ## 물약 단계에 놓아 두는 물약
var _note := ""
var _panel := Control.new()
var _walls: Array[Shutter] = []


func _enter_tree() -> void:
	(get_parent() as Room).held = true


func _ready() -> void:
	z_index = 6
	Game.bag = [{id = "sword", level = 0, wait = 0.0}]
	Game.hand = 0
	Game.potions = 0
	for at in gates:
		var wall := Shutter.new()
		wall.position = at
		add_child(wall)
		_walls.append(wall)
	for w: Array in WAVES:
		for m: Array in w:
			Mob.warm(m[0])
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.draw.connect(_draw_panel)
	layer.add_child(_panel)
	Game.damaged.connect(_on_damaged)


func _physics_process(delta: float) -> void:
	_clock += delta
	queue_redraw()
	_panel.queue_redraw()
	var p := Game.main.player
	if Game.main.hud.talking() or Game.main.tale:
		return
	_pop += delta
	_last += delta
	_struck += delta
	if Game.hp < 25.0: # 훈련에서는 쓰러지지 않는다
		Game.add_hp(Game.max_hp)
	if _rest > 0.0:
		_rest -= delta
		if _rest <= 0.0:
			_next()
	elif step < STEPS.size():
		_check(p, delta)
	_was = p.rig.current
	_dashing = p.state == Player.DASH


func _check(p: Player, delta: float) -> void:
	var at := p.position
	var stood := p.is_on_floor()
	match step:
		0: _pass(at.x > 10.4 * 64)
		1: _pass(stood and at.x > 13 * 64 and at.y < 15.2 * 64)
		2: _pass(stood and at.x > 22 * 64 and at.y < 11.2 * 64)
		3: _pass(at.x > LEFT and at.y > 14 * 64)
		4: _pass(p.state == Player.DASH and not _dashing)
		5: _dodge(delta)
		8: _pass(Game.bag.size() > 1)
		9: _pass(p.rig.current == &"swap" and _was != &"swap")
		10: _pass(not p._echo.is_empty() and _last > 1.0)
		11:
			if not _begun and Game.potions == 0 and _potion == null: # 바닥에 놓인 물약을 주워서 마셔 본다
				_potion = Pickup.new()
				_potion.kind = "heal"
				_potion.position = Vector2(STEPS[11][4].x * 64, FLOOR - 52)
				_potion._resting = true
				get_parent().add_child(_potion)
				(_potion.get_node("Art") as Sprite2D).scale = Vector2.ONE * 1.25
			if not _begun and Game.potions > 0:
				_begun = true
				Game.hp = minf(Game.hp, 50.0)
			_pass(_begun and Game.potions == 0)
		12:
			if not _begun and at.x > 80 * 64:
				_begun = true
				_call()


func _pass(ok: bool) -> void:
	if not ok or _rest > 0.0:
		return
	count += 1
	_last = 0.0
	_note = ""
	Game.main.fx.star(Game.main.player.center() + Vector2(0, -90), 0.7, Color("fff6c8"))
	if count < STEPS[step][3]:
		Game.sfx("coin", -4.0, 0.0)
		return
	Game.sfx("heal", -5.0, 0.0, 1.15)
	_rest = 0.85


func _next() -> void:
	if OPENS.has(step):
		_walls[OPENS[step]].open()
	step += 1
	count = 0
	_begun = false
	_pop = 0.0
	Game.skill_wait = 0.0
	if step < STEPS.size():
		return
	Game.main.trained()
	Game.add_hp(Game.max_hp)
	(get_parent() as Room).held = false # 문이 열린다


## 격벽에 달린 눈이 붉은 자리를 비추고 쏜다. 돌진으로 뚫어야만 센다. 돌진을 기다리는 중에도 쉬지 않고 나온다(차오르는 1.35초 안에 돌진이 다시 찬다)
func _dodge(delta: float) -> void:
	if is_instance_valid(_shot):
		if _shot._age < _shot.wait + _shot.live:
			_shot_hp = minf(_shot_hp, Game.hp)
			var p := Game.main.player
			if _shot._age >= _shot.wait and p.position.x > LEFT and (p.state == Player.DASH or p._dashed > 0.0):
				_through = true
			return
		_shot = null
		_gap = 1.0
		if _shot_hp < Game.max_hp:
			_note = "조금 일찍 눌렀거나 늦었다. 다 차오르는 순간에 다시!"
			Game.sfx("clang", -14.0, 0.0)
			Game.add_hp(Game.max_hp)
		elif not _through:
			_note = "피했지만 돌진이 아니었다. 붉은 자리 안에서 돌진으로!"
			Game.sfx("clang", -14.0, 0.0)
		else:
			_pass(true)
		return
	_gap -= delta
	if _gap > 0.0:
		return
	_through = false
	var tall := 110.0 if count == 0 else 330.0
	Game.add_hp(Game.max_hp)
	_shot_hp = Game.max_hp
	_shot = Danger.line(Vector2(gates[0].x - 34, FLOOR - tall / 2), Vector2(LEFT, FLOOR - tall / 2), {wide = tall, wait = 1.35, live = 0.12, damage = 5.0, color = Color("ff5a7a"), sound = "laser"})


func _on_damaged(_mob: Mob, _amount: float) -> void:
	var now := Game.main.player.rig.current
	if step == 6:
		_pass(now == &"attack3" and _last > 0.5)
	elif step == 7:
		_pass(_struck < 1.5 or now == &"skill")


func _call() -> void:
	var room: Room = get_parent()
	for m: Array in WAVES[_wave]:
		room.summon(m[0], Vector2(m[1] * 64, FLOOR))
		room.alive.back().gone.connect(func(_who: Mob) -> void:
			_pass(true)
			if room.alive.is_empty():
				_wave += 1
				if _wave < WAVES.size():
					get_tree().create_timer(0.7).timeout.connect(_call)
				else:
					Game.slow(0.5, 0.25))


func _process(_delta: float) -> void:
	if Game.main.player.rig.current == &"skill": # 날아간 뒤에 맞히는 스킬도 센다
		_struck = 0.0


## 가야 할 곳 위에서 까딱이는 화살표
func _draw() -> void:
	if _rest > 0.0 or Game.main.hud.talking():
		return
	var at := Vector2(95.4, 17) if step >= STEPS.size() else STEPS[step][4] as Vector2
	if step == 12 and not _begun:
		at = Vector2(82, 17)
	elif step == 11:
		if _begun:
			return
		var c := Vector2(at.x * 64, FLOOR - 64) # 놓인 물약 뒤에서 빛난다
		for i in 3:
			draw_circle(c, 78.0 - i * 20 + 5 * sin(_clock * 4), Color(0.49, 1, 0.66, 0.13))
	if at == Vector2.ZERO:
		return
	if absf(at.x * 64 - Game.main.player.position.x) < 90 and step not in [0, 1, 2]: # 다 왔으면 설명을 가리지 않는다
		return
	at = at * 64 + Vector2(0, (-330.0 if step >= STEPS.size() else -150.0) + 10 * sin(_clock * 5))
	var tip := PackedVector2Array([at + Vector2(-14, -44), at + Vector2(14, -44), at + Vector2(14, -14), at + Vector2(32, -14), at + Vector2(0, 22), at + Vector2(-32, -14), at + Vector2(-14, -14)])
	draw_colored_polygon(tip, Color("ffe27a"))
	tip.append(tip[0])
	draw_polyline(tip, Fx.LINE, 7.0)


func _write(at: Vector2, text: String, px: int, color := Color.WHITE) -> float:
	_panel.draw_string_outline(Game.font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(px * 0.3), Fx.LINE)
	_panel.draw_string(Game.font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)
	return _long(text, px)


func _long(text: String, px: int) -> float:
	return Game.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x


## 지금 할 일 [이름, 누를 키, 글, 몇 번]. 물약은 줍기 전에는 누를 키가 없다
func lesson() -> Array:
	if step >= STEPS.size():
		return ["훈련 끝", ["interact"], "문을 열고 준비 장소로 가자", 0]
	if step == 11 and not _begun:
		return ["물약", [], "앞에 놓인 물약을 줍자. 다가가면 저절로 줍는다", 1]
	return STEPS[step]


## 위쪽 판: 몇 번째인지, 누를 키, 할 일. 키는 바꾼 대로 나오고, 누르고 있으면 들어간다
func _draw_panel() -> void:
	if Game.main.hud.talking() or Game.main.tale:
		return
	var over := step >= STEPS.size()
	var now := lesson()
	var keys := 0.0
	for k: String in now[1]:
		keys += _cap_wide(k) + 12
	var pips: float = now[3] * 34.0 if now[3] > 1 else 0.0
	var wide := maxf(keys + 18 + _long(now[2], 30) + (pips + 20 if pips else 0.0), 460.0) + 72
	var box := Rect2(_panel.size.x / 2 - wide / 2, 84 - 40 * pow(1 - minf(_pop * 4, 1), 2), wide, 138)
	var done := _rest > 0.0
	_panel.draw_rect(box.grow(6), Fx.LINE)
	_panel.draw_rect(box, Color(0.13, 0.09, 0.22, 0.96))
	_panel.draw_rect(Rect2(box.position, Vector2(wide, 6)), Color("7dffa8") if done or over else Color("8ff0ff"))
	var x := box.position.x + 36
	x += _write(Vector2(x, box.position.y + 44), now[0], 28, Color("7dffa8") if done or over else Color("8ff0ff")) + 16
	if done:
		_write(Vector2(x, box.position.y + 44), "좋아!", 28, Color("ffe27a"))
	elif _note:
		_write(Vector2(x, box.position.y + 44), _note, 24, Color("ffb0b8"))
	if not over:
		var part := "%d / %d" % [step + 1, STEPS.size()]
		if _note == "" or done:
			_write(Vector2(box.end.x - 36 - _long(part, 22), box.position.y + 42), part, 22, Color("9aa4c4"))
	x = box.position.x + 36
	for k: String in now[1]:
		x += _cap(k, Vector2(x, box.position.y + 66)) + 12
	x += 18 if now[1] else 0
	x += _write(Vector2(x, box.position.y + 102), now[2], 30) + 20
	for i in now[3] if now[3] > 1 else 0:
		_panel.draw_circle(Vector2(x + 15 + i * 34, box.position.y + 92), 13, Fx.LINE)
		_panel.draw_circle(Vector2(x + 15 + i * 34, box.position.y + 92), 9, Color("7dffa8") if i < count else Color("5a5078"))


func _cap_wide(k: String) -> float:
	return maxf(54.0, _long(Game.key_text(k), 28) + 30) if Game.KEYS.has(k) else _long(k, 30)


func _cap(k: String, at: Vector2) -> float:
	var w := _cap_wide(k)
	if not Game.KEYS.has(k):
		_write(at + Vector2(0, 36), k, 30, Color("cfe0ff"))
		return w
	var down := 5.0 if Input.is_action_pressed(k) else 0.0
	_panel.draw_rect(Rect2(at + Vector2(-3, down - 3), Vector2(w + 6, 56 - down)), Fx.LINE)
	_panel.draw_rect(Rect2(at + Vector2(0, down), Vector2(w, 50 - down)), Color("ffe27a") if down else Color("f4ecff"))
	_panel.draw_rect(Rect2(at + Vector2(0, 42 + down * 0.6), Vector2(w, 8 - down * 0.6)), Color("b9b0d8"))
	_panel.draw_string(Game.font, at + Vector2(w / 2 - _long(Game.key_text(k), 28) / 2, 33 + down), Game.key_text(k), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("2a1838"))
	return w


## 구역을 막는 격벽. 단계를 마치면 위로 올라간다. 가운데 눈이 감겨 있다가 열릴 때 뜬다
class Shutter extends StaticBody2D:
	const TALL := 9 * 64.0
	const WIDE := 58.0
	var _up := 0.0
	var _open := false
	var _shape := CollisionShape2D.new()

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var box := RectangleShape2D.new()
		box.size = Vector2(WIDE, TALL)
		_shape.shape = box
		_shape.position.y = -TALL / 2
		add_child(_shape)

	func open() -> void:
		_open = true
		_shape.set_deferred("disabled", true)
		Game.sfx("shutter", -3.0, 0.0)
		Game.shake(0.25)
		var t := create_tween()
		t.tween_interval(0.2)
		t.tween_property(self, "_up", 1.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var low := -(TALL - 40) * _up # 다 올라가면 천장에 밑단만 남는다
		var body := Rect2(-WIDE / 2, -TALL, WIDE, TALL + low)
		draw_rect(body.grow_individual(5, 0, 5, 0), Color("22100c").lerp(Fx.LINE, 0.7))
		draw_rect(body, Color("6a6288"))
		draw_rect(Rect2(body.position, Vector2(14, body.size.y)), Color("8a82ac"))
		draw_rect(Rect2(body.position + Vector2(WIDE - 12, 0), Vector2(12, body.size.y)), Color("4a4268"))
		var y := low
		while y > -TALL + 20: # 가로 마디
			draw_rect(Rect2(-WIDE / 2 - 3, y - 12, WIDE + 6, 12), Fx.LINE)
			draw_rect(Rect2(-WIDE / 2, y - 9, WIDE, 5), Color("a29ac4"))
			y -= 72
		var c := Vector2(0, low - 150)
		if c.y < -TALL + 40:
			return
		draw_circle(c, 31, Fx.LINE)
		draw_circle(c, 25, Color("fff4ee") if _open else Color("ff8a98"))
		if _open:
			draw_circle(c, 12, Color("7dffa8"))
			draw_circle(c, 5, Fx.LINE)
		else:
			draw_circle(c, 13, Color("d8283c"))
			draw_circle(c, 5, Fx.LINE)
