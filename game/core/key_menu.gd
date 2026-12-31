class_name KeyMenu
extends Control
## Esc(패드 Start)로 여는 멈춤 화면. 여기서 조작 키를 바꾼다. 줄을 고르고 Enter나 클릭한 다음 새 키를 누르면 된다.
## 다른 동작이 쓰던 키를 고르면 둘을 서로 바꾼다. 저장은 Game.saved.keys에 한다

const ROWS := [
	["left", "왼쪽으로"], ["right", "오른쪽으로"], ["jump", "점프"], ["down", "아래  (점프와 함께 눌러 발판에서 내려가기)"],
	["attack", "공격 · 대화 넘기기"], ["skill", "스킬"], ["dash", "돌진"], ["swap", "무기 교체"], ["potion", "물약 마시기"], ["interact", "문 열기 · 고르기"],
]
const WIDE := 1120.0
const TALL := 62.0

var at := 0 ## 고른 줄. ROWS 다음은 기본값으로, 그다음은 닫기
var waiting := false ## 새 키를 기다리는 중
var _note := ""
var _bad := false
var _t := 0.0
var _ends := ["기본값으로 되돌리기", "닫고 계속하기"] ## 맨 아래 단추. 훈련장에서는 건너뛰기가 하나 더 있다


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	get_tree().paused = true
	if Game.main.room.held:
		_ends.append("훈련 건너뛰기")
	Game.sfx("pop", -8.0, 0.0)


func close() -> void:
	get_tree().paused = false
	Game.sfx("pop", -8.0, 0.0, 0.8)
	queue_free()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _panel() -> Rect2:
	return Rect2(size / 2 - Vector2(WIDE, 990) / 2, Vector2(WIDE, 990))


func _row(i: int) -> Rect2:
	var p := _panel()
	if i < ROWS.size():
		return Rect2(p.position + Vector2(40, 134 + i * (TALL + 6)), Vector2(WIDE - 80, TALL))
	var w := (WIDE - 80 + 20) / _ends.size()
	return Rect2(p.position + Vector2(40 + (i - ROWS.size()) * w, 902), Vector2(w - 20, 62))


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if not waiting:
			for i in ROWS.size() + _ends.size():
				if _row(i).has_point(event.position):
					at = i
		return
	if event is InputEventJoypadMotion:
		return
	get_viewport().set_input_as_handled() # 뒤에 멈춰 있는 게임으로 새지 않게 한다
	if not event.is_pressed() or event.is_echo() and waiting:
		return
	if waiting:
		if event is InputEventKey:
			_take(event)
		elif event is InputEventMouseButton or event is InputEventJoypadButton:
			waiting = false
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			for i in ROWS.size() + _ends.size():
				if _row(i).has_point(event.position):
					at = i
					_choose()
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		close()
	elif event.is_action_pressed("ui_down", true):
		_move(1 if at < ROWS.size() else ROWS.size() + _ends.size() - at)
	elif event.is_action_pressed("ui_up", true):
		_move(-1 if at <= ROWS.size() else ROWS.size() - 1 - at)
	elif at >= ROWS.size() and (event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")):
		at = ROWS.size() + posmod(at - ROWS.size() + (1 if event.is_action_pressed("ui_right") else -1), _ends.size())
	elif event.is_action_pressed("ui_accept"):
		_choose()


func _move(d: int) -> void:
	at = posmod(at + d, ROWS.size() + _ends.size())
	_note = ""
	Game.sfx("pop", -16.0, 0.0)


func _choose() -> void:
	_note = ""
	if at < ROWS.size():
		waiting = true
		Game.sfx("pop", -8.0, 0.0)
	elif at == ROWS.size():
		Game.reset_keys()
		_say("모든 키를 처음대로 되돌렸어요")
	else:
		close()
		if at == ROWS.size() + 2:
			Game.main.trained()
			Game.main.go("camp", "camp")


func _say(text: String, bad := false) -> void:
	_note = text
	_bad = bad
	Game.sfx("clang" if bad else "coin", -10.0, 0.0)


func _take(event: InputEventKey) -> void:
	var key: Key = event.physical_keycode if event.physical_keycode else event.keycode
	if key == KEY_ESCAPE:
		waiting = false
		return
	if key == KEY_NONE or key in [KEY_META, KEY_CAPSLOCK, KEY_PRINT]:
		_say("그 키는 쓸 수 없어요. 다른 키를 눌러 주세요", true)
		return
	waiting = false
	var other := Game.rebind(ROWS[at][0], key)
	if other:
		_say("%s 키와 서로 바꿨어요" % String(_name(other)).get_slice("  (", 0))
	else:
		_say("%s 키로 정했어요" % Game.key_name(key))


func _name(action: String) -> String:
	for r: Array in ROWS:
		if r[0] == action:
			return r[1]
	return action


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.02, 0.1, 0.72))
	var p := _panel()
	draw_rect(p.grow(7), Fx.LINE)
	draw_rect(p, Color("2a2044"))
	draw_rect(Rect2(p.position, Vector2(p.size.x, 7)), Color("8ff0ff"))
	_text(p.position + Vector2(44, 72), "키 설정", 46)
	_text(p.position + Vector2(WIDE - 44, 68), "Esc  닫고 계속하기", 25, Color("9aa4c4"), 1.0)
	for i in ROWS.size():
		var r := _row(i)
		var on := i == at
		draw_rect(r, Color("4a3a78") if on else Color("352a58"))
		if on:
			draw_rect(r, Color("8ff0ff"), false, 3)
		_text(r.position + Vector2(24, 41), ROWS[i][1], 27, Color.WHITE if on else Color("d8d4f0"))
		var action: String = ROWS[i][0]
		if on and waiting:
			_text(Vector2(r.end.x - 24, r.position.y + 41), "새 키를 누르세요  (Esc 취소)", 27, Color(1, 0.89, 0.48, 0.65 + 0.35 * sin(_t * 7)), 1.0)
			continue
		var word := Game.key_text(action)
		var w := maxf(56, Game.font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 30)
		var cap := Rect2(r.end.x - 224 - w / 2, r.position.y + 8, w, 44)
		draw_rect(cap.grow(3), Fx.LINE)
		draw_rect(cap, Color("f4ecff"))
		draw_rect(Rect2(cap.position + Vector2(0, 37), Vector2(w, 7)), Color("b9b0d8"))
		draw_string(Game.font, cap.position + Vector2(w / 2 - Game.font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x / 2, 32), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color("2a1838"))
		_text(Vector2(r.end.x - 18, r.position.y + 39), "  ".join(Game.spare_keys(action).map(Game.key_name)), 21, Color("8f88b4"), 1.0)
	if _note:
		_text(Vector2(size.x / 2, p.position.y + 866), _note, 27, Color("ff9a9a") if _bad else Color("7dffa8"), 0.5)
	else:
		_text(Vector2(size.x / 2, p.position.y + 866), "↑ ↓ 와 Enter, 또는 마우스로 고르세요.   오른쪽의 흐린 글자는 함께 쓸 수 있는 키", 23, Color("9aa4c4"), 0.5)
	for i in _ends.size():
		var r := _row(ROWS.size() + i)
		var on := at == ROWS.size() + i
		draw_rect(r.grow(3), Fx.LINE)
		draw_rect(r, Color("5a4690") if on else Color("40336a"))
		if on:
			draw_rect(r, Color("8ff0ff"), false, 3)
		_text(r.get_center() + Vector2(0, 10), _ends[i], 28, Color.WHITE, 0.5)


func _text(pos: Vector2, text: String, px: int, color := Color.WHITE, align := 0.0) -> void:
	pos.x -= Game.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x * align
	draw_string(Game.font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)
