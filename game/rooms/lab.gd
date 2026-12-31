class_name Lab
extends Node2D
## 무기 시험장에만 있는 것: 지금 동작의 프레임과 피해를 보여 주는 판, 판정 범위 그리기, 되살아나는 적.
## 숫자 키 1 판정 범위 · 2 느리게 보기 · 3 스킬과 돌진 대기 없음 · 4 적이 공격함 · 5 적 바꾸기

const RATES := [1.0, 0.5, 0.2]
const NAMES := {attack1 = "1타", attack2 = "2타", attack3 = "3타", attack4 = "4타", attack5 = "5타", reload = "장전", air_attack = "공중 공격", air_slam = "착지 내려찍기", skill = "스킬", swap = "교체 스킬", dash = "돌진"}
const FOES := ["basic", "guard", "bat", "horn", "worm", "bomb", "bite", "laser", "wizard", "cry", "flower"]

@export var spots: PackedVector2Array = [] ## 움직이는 적이 나타나는 자리

var boxes := true
var rate := 0
var ready_all := false
var fight := false
var foe := 0
var hits := 0
var total := 0.0
var last := 0.0
var _first_at := 0.0
var _last_at := -9.0
var _clock := 0.0
var _marks: Array = [] ## 방금 때린 판정 [범위, 남은 시간]
var _live := {} ## 자리 번호 → 적
var _back := {} ## 자리 번호 → 되살아날 때까지
var _panel: Control
var _taps: Array[Rect2] = [] ## 판에서 두드릴 수 있는 글자들
var _move := "" ## 마지막으로 쓴 동작
var _frame := 0.0
var _counter := false ## 튕겨낸 뒤의 반격이었나
var _rate := -1.0 ## 활을 당긴 정도


func _ready() -> void:
	z_index = 60
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	_panel = Control.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.draw.connect(_draw_panel)
	layer.add_child(_panel)
	Game.damaged.connect(_on_damaged)
	Game.main.player.struck.connect(func(r: Rect2) -> void: _marks.append([r, 0.12]))
	for i in spots.size():
		_back[i] = 0.6


func _exit_tree() -> void:
	Game.test_rate = 1.0


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed: # 판의 글자를 두드려도 된다
		for i in _taps.size():
			if _taps[i].has_point(event.position):
				_toggle(KEY_1 + i)
		return
	if not event is InputEventKey or not event.pressed or event.echo or Game.is_control(event):
		return
	_toggle(event.physical_keycode)


func _toggle(key: int) -> void:
	match key:
		KEY_1: boxes = not boxes
		KEY_2:
			rate = (rate + 1) % RATES.size()
			Game.test_rate = RATES[rate]
		KEY_3: ready_all = not ready_all
		KEY_4:
			fight = not fight
			for m: Mob in _live.values():
				m.calm = not fight
		KEY_5:
			foe = (foe + 1) % FOES.size()
			for i: int in _live.keys():
				var m: Mob = _live[i]
				Game.main.room.alive.erase(m)
				m.queue_free()
				_back[i] = 0.1
			_live.clear()
		_: return
	Game.sfx("coin", -12.0)


func _on_damaged(_mob: Mob, amount: float) -> void:
	if _clock - _last_at > 1.5: # 잠깐 쉬었다가 때리면 새로 센다
		hits = 0
		total = 0.0
		_first_at = _clock
	hits += 1
	total += amount
	last = amount
	_last_at = _clock


func per_second() -> float:
	return total / maxf(_last_at - _first_at, 1.0)


func _physics_process(delta: float) -> void:
	_clock += delta
	var p := Game.main.player
	if ready_all:
		Game.skill_wait = 0.0
		Game.swap_wait = 0.0
		p.dash_wait = 0.0
	if Game.hp < 50.0: # 시험장에서는 쓰러지지 않는다
		Game.add_hp(Game.max_hp)
	for i: int in _back.keys():
		_back[i] -= delta
		if _back[i] <= 0.0:
			_back.erase(i)
			_call(i)
	if p.state == Player.ATTACK or p.state == Player.DASH:
		_move = "charge" if p.charge_rate() >= 0.0 else p.rig.current
		_rate = p.charge_rate()
		_counter = p._counter and p.state == Player.ATTACK
		_frame = p.rig.time() * 60.0
	for m: Array in _marks:
		m[1] -= delta
	_marks = _marks.filter(func(m: Array) -> bool: return m[1] > 0.0)
	queue_redraw()
	_panel.queue_redraw()


func _call(i: int) -> void:
	var room := Game.main.room
	Mob.warm(FOES[foe])
	room.summon(FOES[foe], spots[i])
	var m: Mob = room.alive.back()
	m.calm = not fight
	_live[i] = m
	m.gone.connect(func(_who: Mob) -> void:
		_live.erase(i)
		_back[i] = 1.4)


func _draw() -> void:
	if not boxes:
		return
	for m: Mob in get_tree().get_nodes_in_group("mobs"):
		if m.can_be_hit():
			_box(m.hurt_rect(), Color("5fe08a"), 0.1)
	_box(Game.main.player.hurt_rect(), Color("8ff0ff"), 0.1)
	for b: Bolt in get_tree().get_nodes_in_group("bolts"):
		if b.visible and b.box != Vector2.ZERO:
			_box(b._rect(), Color("ffd23a"), 0.2)
	for m: Array in _marks:
		_box(m[0], Color("ff4a5a"), 0.13)


func _box(r: Rect2, color: Color, fill: float) -> void:
	draw_rect(r, Color(color, fill))
	draw_rect(r, color, false, 3.0)


func _text(at: Vector2, text: String, px := 24, color := Color.WHITE) -> void:
	_panel.draw_string_outline(Game.font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(px * 0.34), Fx.LINE)
	_panel.draw_string(Game.font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)


func _draw_panel() -> void:
	var off := _panel.size.x / 2 - 358 if Game.touch else 0.0 # 휴대폰에서는 왼쪽 위에 체력이 있다
	_panel.draw_set_transform(Vector2(off, 0))
	_taps.clear()
	_panel.draw_rect(Rect2(28, 24, 660, 236), Color(0.1, 0.06, 0.18, 0.72))
	var rig := Game.main.player.rig
	var key := "%s/%s" % [rig.weapon, _move]
	if _move == "charge":
		_text(Vector2(50, 66), "%s · 당기는 중" % Weapons.DATA[Game.weapon].name, 28)
		_text(Vector2(560, 66), "%d%%" % roundi(_rate * 100), 24, Color("ffe27a"))
		_panel.draw_rect(Rect2(50, 86, 616, 26), Color("5a5078"))
		_panel.draw_rect(Rect2(50, 86, 616 * _rate, 26), Color("ffd23a") if _rate >= 1.0 else Color("e8a04a") if _rate >= Player.CHARGE_MIN else Color("9aa4c4"))
	elif _move == "" or not rig.player.has_animation(key):
		_text(Vector2(50, 66), Weapons.DATA[Game.weapon].name + " · 공격해 보세요", 28)
	else:
		var frames := roundi(rig.player.get_animation(key).length * 60)
		_text(Vector2(50, 66), "%s · %s" % [Weapons.DATA[Game.weapon].name, "튕겨내기 반격" if _counter else NAMES.get(_move, _move)], 28)
		_text(Vector2(480, 66), "%d / %d 프레임" % [mini(int(_frame), frames), frames], 24, Color("ffe27a"))
		_timeline(rig.events.get(key, {}), frames)
	_text(Vector2(50, 158), "피해 %d     %d번 맞음     합계 %d     초당 %d" % [roundi(last), hits, roundi(total), roundi(per_second())], 26, Color("ffe9d0"))
	var x := 50.0
	for q: Array in [["1 범위", boxes], ["2 속도 %d%%" % roundi(RATES[rate] * 100), rate > 0], ["3 대기 없음", ready_all], ["4 적 공격", fight], ["5 적 바꾸기", false]]:
		_text(Vector2(x, 202), q[0], 22, Color("8ff0ff") if q[1] else Color("9aa4c4"))
		var w := Game.font.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		_taps.append(Rect2(x + off - 10, 166, w + 20, 54))
		x += w + 24
	_text(Vector2(50, 240), ("[ · ] 무기 넘기기     %s 두 무기 바꾸기     F8 강화 (지금 +%d)" % [Game.key_text("swap"), Game.level]) if OS.is_debug_build() and not Game.touch else "위 글자를 누르거나 두드리면 바뀐다", 22, Color("9aa4c4"))


## 동작 한 번을 프레임으로 늘어놓은 막대. 빨강은 맞는 순간, 초록은 다음 동작으로 이을 수 있는 때, 연두는 망치를 돌진으로 끊을 수 있는 때
func _timeline(e: Dictionary, frames: int) -> void:
	var w := 616.0 / frames
	var on: float = e.get("contact", e.get("hit_on", INF))
	var heavy: bool = Weapons.DATA[Game.weapon].has("heavy") and _move != "dash"
	for i in frames:
		var s := i / 60.0
		var c := Color("5a5078")
		if s >= e.get("cancel", INF) - 0.001:
			c = Color("3fae74")
		elif heavy and s >= e.get("hit_off", INF) + 0.03:
			c = Color("a8d850")
		if s >= e.get("flurry_on", INF) - 0.001 and s < e.get("flurry_off", -1.0):
			c = Color("ff4a5a")
		if s >= on - 0.001 and s < e.get("hit_off", -1.0):
			c = Color("ff4a5a")
		for what: String in ["cast", "slam", "crash", "finish", "load"]:
			if e.has(what) and roundi(e[what] * 60) == i:
				c = Color("ff4a5a")
		_panel.draw_rect(Rect2(50 + i * w, 86, maxf(w - 1.5, 1.0), 26), c)
	_panel.draw_rect(Rect2(50 + clampf(_frame, 0, frames - 1) * w, 80, maxf(w, 4.0), 38), Color.WHITE)
