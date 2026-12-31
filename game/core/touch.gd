class_name Touch
extends Control
## 휴대폰 조작. 화면을 만지면 나타나고 키보드나 패드를 누르면 사라진다(Game.touch).
## 왼쪽은 엄지를 대는 곳에 생기는 막대, 오른쪽은 단추. 누른 것은 키보드와 똑같은 동작(InputEventAction)으로 보낸다.
## 이야기와 대화는 아무 데나 두드리면 넘어가고, 오른쪽 아래 "건너뛰기"는 Esc와 같다

## 단추 {동작 [오른쪽 아래에서 떨어진 자리, 반지름]}
const BUTTONS := {
	attack = [Vector2(-190, -180), 108.0], jump = [Vector2(-418, -128), 86.0], dash = [Vector2(-376, -326), 82.0],
	skill = [Vector2(-186, -408), 84.0], swap = [Vector2(-366, -512), 68.0], potion = [Vector2(-584, -226), 62.0], interact = [Vector2(-574, -404), 76.0],
}
const NAMES := {attack = "공격", jump = "점프", dash = "돌진", skill = "스킬", swap = "교체", potion = "물약", interact = "확인", left = "←", right = "→", down = "↓"}
const REACH := 92.0 ## 막대를 끝까지 민 거리
const TINT := {attack = "ff5a6a", jump = "5fc8f0", dash = "b98cff", skill = "ffb84d", swap = "ffd23a", potion = "7dffa8", interact = "ffe27a"}

static var inset := 0.0 ## 카메라 구멍을 피해 양옆에서 들이는 만큼

var _fingers := {} ## 손가락 번호 → 동작 이름 또는 "stick"
var _sent := {} ## 지금 누르고 있는 것으로 보낸 동작
var _base := Vector2.ZERO
var _knob := Vector2.ZERO
var _near: Node2D ## 가까이 있는 문이나 물건
var _clock := 0.0
var _icons := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	for id: String in Weapons.LIST:
		_icons[id] = load("res://player/art/w_%s.png" % id)
	_icons.potion = load("res://world/art/heal.png")
	get_viewport().size_changed.connect(_measure)
	_measure()


func _measure() -> void:
	inset = 0.0
	if OS.has_feature("web"):
		var gap: Variant = JavaScriptBridge.eval("(()=>{const s=getComputedStyle(document.documentElement);return Math.max(parseFloat(s.getPropertyValue('--sal'))||0,parseFloat(s.getPropertyValue('--sar'))||0)/innerWidth})()")
		if gap != null:
			inset = float(gap) * get_viewport_rect().size.x
	_rest()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		let_go()


func _rest() -> void:
	_base = Vector2(inset + 240, get_viewport_rect().size.y - 220)
	_knob = _base


## 손을 모두 뗀 것으로 친다
func let_go() -> void:
	_fingers.clear()
	for action: String in _sent.keys():
		_send(action, false)
	_rest()


func _send(action: String, down: bool) -> void:
	if down == _sent.has(action):
		return
	if down:
		_sent[action] = true
	else:
		_sent.erase(action)
	_event(action, down)


func _event(action: String, down: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)


## 두드려서 넘기는 화면인가
func _reading() -> bool:
	var m := Game.main
	return m.tale != null or m.cut != null or m.hud.talking() or m.hud.over or m.hud.win


func _skippable() -> bool:
	return Game.main.tale != null or Game.main.cut != null


static func skip_rect(screen: Vector2) -> Rect2:
	return Rect2(screen.x - 330 - inset, screen.y - 118, 300, 88)


func _pause_at() -> Vector2:
	return Vector2(size.x - 84 - inset, 78)


func _spot(action: String) -> Vector2:
	return size + BUTTONS[action][0] - Vector2(inset, 0)


func _shown(action: String) -> bool:
	match action:
		"swap": return Game.bag.size() > 1
		"interact": return _near != null
	return true


func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton:
		if Game.touch and event.is_pressed():
			let_go()
			_turn(false)
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if not Game.touch:
				_turn(true)
			_press(event.index, event.position)
		elif _fingers.has(event.index):
			var was: String = _fingers[event.index]
			_fingers.erase(event.index)
			if was == "stick":
				_rest()
				_steer()
			else:
				_send(was, false)
	elif event is InputEventScreenDrag and _fingers.get(event.index, "") == "stick":
		_knob = event.position
		if _knob.distance_to(_base) > REACH * 1.35: # 멀리 밀면 막대가 따라온다. 방향을 바로 뒤집을 수 있다
			_base = _knob + (_base - _knob).normalized() * REACH * 1.35
		_steer()


func _turn(on: bool) -> void:
	Game.touch = on
	if Game.main.room:
		Game.main.room.queue_redraw()


func _press(finger: int, at: Vector2) -> void:
	if _reading():
		let_go()
		if _skippable() and skip_rect(size).grow(20).has_point(at):
			_event("ui_cancel", true)
			_event("ui_cancel", false)
		else:
			_event("attack", true)
			_event("attack", false)
		return
	if at.distance_to(_pause_at()) < 74:
		let_go()
		_event("pause", true)
		_event("pause", false)
		return
	var best := ""
	var least := 1.0
	for action: String in BUTTONS: # 단추 사이를 눌러도 가까운 쪽이 눌린다
		if _shown(action):
			var far: float = at.distance_to(_spot(action)) / (BUTTONS[action][1] * 1.28)
			if far < least:
				least = far
				best = action
	if best:
		_fingers[finger] = best
		_send(best, true)
		return
	if at.x < size.x * 0.45 and at.y > size.y * 0.3 and not _fingers.values().has("stick"):
		_fingers[finger] = "stick"
		_base = Vector2(maxf(at.x, inset + 110), minf(at.y, size.y - 110))
		_knob = at
		_steer()


func _steer() -> void:
	var d := (_knob - _base) / REACH if _fingers.values().has("stick") else Vector2.ZERO
	_send("left", d.x < -0.26)
	_send("right", d.x > 0.26)
	_send("down", d.y > 0.62 and absf(d.x) < 0.8)


func _process(delta: float) -> void:
	_clock += delta
	_near = null
	if Game.touch and Game.main.room and Game.main.player.control:
		var p := Game.main.player.position
		for n in Game.main.room.get_children() + Game.main.room.get_node("Doors").get_children():
			var here: bool = n is Door and n.near() or (n is Tale or n is Booth or n is Pickup and n.goods) and n._near
			if here and (_near == null or absf(n.position.x - p.x) < absf(_near.position.x - p.x)):
				_near = n
		if _near == null and _sent.has("interact"):
			_send("interact", false)
	if not _sent.is_empty() and (_reading() or not Game.touch):
		let_go()
	queue_redraw()


func _write(at: Vector2, text: String, px: int, color := Color.WHITE) -> void:
	at.x -= Game.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2
	draw_string_outline(Game.font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(px * 0.34), Color(Fx.LINE, color.a))
	draw_string(Game.font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)


func _draw() -> void:
	if not Game.touch:
		return
	if _reading():
		if _skippable():
			var r := skip_rect(size)
			draw_rect(r, Color(0.1, 0.05, 0.16, 0.6))
			draw_rect(r, Color(1, 0.9, 0.75, 0.5), false, 3)
			_write(r.get_center() + Vector2(0, 11), "건너뛰기", 32, Color(1, 0.94, 0.84, 0.92))
		return
	# 멈춤
	var c := _pause_at()
	draw_circle(c, 46, Color(0.1, 0.06, 0.18, 0.5))
	draw_arc(c, 46, 0, TAU, 40, Color(1, 1, 1, 0.55), 4)
	for x: float in [-13, 5]:
		draw_rect(Rect2(c + Vector2(x, -17), Vector2(9, 34)), Color(1, 1, 1, 0.85))
	if not Game.main.player.control:
		return
	# 훈련장에서는 지금 쓸 단추가 빛난다
	var lesson: Node = Game.main.room.get_node_or_null("Training") if Game.main.room else null
	var ask: Array = lesson.STEPS[lesson.step][1] if lesson and lesson.step < lesson.STEPS.size() else []
	# 막대
	var held := _fingers.values().has("stick")
	draw_circle(_base, 128, Color(0.1, 0.06, 0.18, 0.34))
	draw_arc(_base, 128, 0, TAU, 56, Color(1, 1, 1, 0.55 if held else 0.34), 5)
	for side: Array in [["left", PI], ["right", 0.0], ["down", PI / 2]]:
		var on: bool = _sent.has(side[0])
		var glow: bool = side[0] in ask
		var tip := _base + Vector2.from_angle(side[1]) * 104
		var way := Vector2.from_angle(side[1])
		draw_colored_polygon(PackedVector2Array([tip + way * 15, tip + way.orthogonal() * 16 - way * 8, tip - way.orthogonal() * 16 - way * 8]), Color("ffe27a", 0.6 + 0.4 * sin(_clock * 7)) if glow and not on else Color(1, 1, 1, 0.95 if on else 0.4))
	var knob := _base + (_knob - _base).limit_length(REACH)
	draw_circle(knob, 58, Color(Fx.LINE, 0.55))
	draw_circle(knob, 51, Color(1, 1, 1, 0.6 if held else 0.34))
	for action: String in BUTTONS:
		if _shown(action):
			_button(action, action in ask)


func _button(action: String, ask: bool) -> void:
	var at := _spot(action)
	var r: float = BUTTONS[action][1]
	var down := _sent.has(action)
	var tint := Color(TINT[action])
	var info: Dictionary = Weapons.DATA[Game.weapon]
	var wait := 0.0 ## 다시 찰 때까지 남은 정도
	var left := 0.0
	var under: String = NAMES[action]
	match action:
		"skill":
			left = Game.skill_wait
			wait = clampf(left / info.cool, 0, 1)
			under = info.skill
		"dash":
			wait = clampf(Game.main.player.dash_wait / Player.DASH_COOLDOWN, 0, 1)
		"swap":
			left = Game.swap_wait
			wait = clampf(left / Game.SWAP_COOL, 0, 1)
		"potion":
			under = "물약 %d" % Game.potions
	var dim := action == "potion" and Game.potions == 0
	draw_circle(at, r + 5, Color(Fx.LINE, 0.5))
	draw_circle(at, r, Color(0.16, 0.1, 0.28, 0.5) if not down else Color(tint, 0.62))
	draw_arc(at, r, -PI / 2, -PI / 2 + TAU * (1 - wait), 48, Color(tint, 0.3 if dim else 0.95 if wait <= 0 else 0.6), 6)
	if ask and not down:
		draw_arc(at, r + 12 + 5 * sin(_clock * 7), 0, TAU, 48, Color("ffe27a", 0.85), 7)
	var icon: Texture2D = null
	match action:
		"attack": icon = Weapons.icon(Game.weapon, Game.level)
		"swap":
			var other: Dictionary = Game.bag[1 - Game.hand]
			icon = Weapons.icon(other.id, other.level)
			if left <= 0.0 and Game.main.player.linked(): # 지금 바꾸면 연계가 된다
				draw_arc(at, r + 10 + 5 * sin(_clock * 18), 0, TAU, 48, Color(info.spark), 9)
				under = "연계!"
		"potion": icon = _icons.potion
	if icon:
		var h := r * (1.12 if action == "attack" else 1.0)
		draw_texture_rect(icon, Rect2(at - Vector2(h, h) * 0.5 - Vector2(0, r * 0.16), Vector2(h, h)), false, Color(1, 1, 1, 0.3 if dim else 0.95))
	else:
		_sign(action, at - Vector2(0, r * 0.16), r * 0.4, 0.22 if left > 0.05 else 0.95)
	if left > 0.05:
		_write(at + Vector2(0, 4), "%.1f" % left if action == "skill" else "%d" % ceili(left), 38)
	_write(at + Vector2(0, r * 0.74), under, 24 if r > 70 else 21, Color(1, 1, 1, 0.45 if dim or wait > 0 else 0.96))
	if action == "attack" and Game.level > 0:
		_write(at + Vector2(r * 0.62, -r * 0.6), "+%d" % Game.level, 28, Weapons.glow().lerp(Color.WHITE, 0.25))
	for i in int(info.get("clip", 0)) if action == "attack" else 0: # 눈총에 남은 발
		draw_circle(at + Vector2(-33 + i * 22, -r + 20), 8, Color("ffd23a") if i < Game.main.player.ammo else Color("4a4066"))


## 그림이 없는 단추의 표시
func _sign(action: String, at: Vector2, k: float, show: float) -> void:
	var ink := Color(1, 1, 1, 0.92)
	match action:
		"jump":
			draw_polyline(PackedVector2Array([at + Vector2(-k, k * 0.1), at + Vector2(0, -k * 0.8), at + Vector2(k, k * 0.1)]), ink, 11)
			draw_polyline(PackedVector2Array([at + Vector2(-k, k * 0.85), at + Vector2(0, -k * 0.05), at + Vector2(k, k * 0.85)]), Color(ink, 0.5), 9)
		"dash":
			for x: float in [-0.7, 0.15]:
				draw_polyline(PackedVector2Array([at + Vector2(x * k, -k * 0.75), at + Vector2((x + 0.75) * k, 0), at + Vector2(x * k, k * 0.75)]), Color(ink, 0.55 if x < 0 else 0.92), 11)
		"skill":
			var star := PackedVector2Array()
			for i in 8:
				star.append(at + Vector2.from_angle(i * TAU / 8 - PI / 2) * k * (1.15 if i % 2 == 0 else 0.42))
			draw_colored_polygon(star, Color(Weapons.glow() if Game.level > 0 else Color("fff0c0"), show))
		"interact":
			draw_polyline(PackedVector2Array([at + Vector2(-k * 0.8, 0), at + Vector2(-k * 0.15, k * 0.65), at + Vector2(k * 0.9, -k * 0.7)]), Color("ffe27a"), 12)
