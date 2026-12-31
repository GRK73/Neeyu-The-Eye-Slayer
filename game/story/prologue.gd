class_name Prologue
extends Control
## 처음 켰을 때 나오는 두루마리. 종이가 펼쳐지고 먹그림이 한 장면씩 그려진다. 그림은 art/story/scroll.py가 만든다.
## 공격·점프·↑ 키로 넘기고(그리는 중이면 바로 완성), Esc로 건너뛴다. 준비 장소의 두루마리(rooms/tale.gd)에서 다시 볼 수 있다

signal finished

const TALE := [
	"옛날, 볕이 잘 드는 작은 마을이 있었다.\n밤이면 달도 마을 눈까리들도 마음 놓고 눈을 감았다.",
	"그러던 어느 밤, 하늘이 눈을 떴다.\n마왕이 눈까리 군대를 이끌고 내려왔다.",
	"마을은 하룻밤 사이에 무너졌고,\n살아남은 눈까리는 몇 되지 않았다.",
	"그들은 남은 쇠와 지혜를 모아\n스스로 생각하는 인형을 만들었다. 이름은 니유.",
	"몸이 부서져도 기억은 새 몸으로 옮겨진다.\n니유는 쓰러질 때마다 배우고, 다시 일어선다.",
	"이제 니유가 간다.\n마왕의 눈을 영영 감기기 위해서.",
]
const PITCH := 1800.0 ## 장면 사이의 거리
const PAPER := Vector2(2048, 860)
const PIC := Vector2(1500, 640)
const INK := Color("33190f")
const PX := 46 ## 붓글씨 크기
const LOGO := Vector2(1640, 760)
const STROKES := [0.0, 0.15, 0.29, 0.44, 0.56, 0.63, 0.71, 0.755, 0.79, 0.86, 0.93] ## 붓이 종이에 닿는 때. art/story/title.py의 획 차례
const ENDS := [0.0, 0.16, 0.36, 0.56, 0.68, 0.78] ## 끝 글자의 획
const WRITE := 0.8 ## 제목이 나타나는 시간 가운데 글씨를 쓰는 몫. 그다음에 칼이 지나간다
const ROLL := 104.0 ## 말린 종이의 너비

var pages: Array = range(TALE.size()).map(func(i: int) -> Array: return [i + 1, TALE[i]]) ## [그림 번호, 글귀]
var titled := true ## 마지막에 제목이 나온다
var record := [] ## 엔딩: 제목 대신 끝 글자와 이 기록([이름, 값])으로 맺는다
var page := 0 ## 지금 장면. TALE 다음은 제목
var _open := 0.0 ## 펼쳐진 정도
var _at := 0.0 ## 종이가 지나간 거리(장면 수)
var _drawn: Array[float] = []
var _wrote := 0.0
var _closing := false
var _age := 0.0
var _swap: Tween
var _hand: Font = SystemFont.new()
var _window := Control.new() ## 두 말이 사이로 보이는 종이
var _strip := Control.new()
var _pics: Array[TextureRect] = []
var _words: Array[Control] = [] ## 장면마다 글씨 한 벌, 마지막은 제목
var _logo: Array[TextureRect] = [] ## 먹으로 쓴 제목과 붉은 칼자국
var _struck := 0 ## 소리를 낸 획의 수
var _slashed := -1.0 ## 칼이 지나간 뒤 흐른 시간
var _rolls: Array[TextureRect] = []
var _front := Control.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	if Game.web_look():
		_hand = Game.bundled("serif", 700)
	else:
		_hand.font_names = PackedStringArray(["Gungsuh", "GungsuhChe", "Batang", "Noto Serif KR", "Malgun Gothic"])
		_hand.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	var paper: Texture2D = load("res://story/art/paper.png")
	_window.clip_contents = true
	add_child(_window)
	_window.add_child(_strip)
	var sheet := TextureRect.new()
	sheet.texture = paper
	sheet.stretch_mode = TextureRect.STRETCH_TILE
	sheet.position = Vector2(-PITCH * 2, 0)
	sheet.size = Vector2(PITCH * (pages.size() + 5), PAPER.y)
	_strip.add_child(sheet)
	for i in pages.size():
		var pic := TextureRect.new()
		pic.texture = load("res://story/art/tale%d.png" % pages[i][0])
		pic.position = Vector2(PITCH * i - PIC.x / 2, 36)
		var m := ShaderMaterial.new()
		m.shader = load("res://story/ink.gdshader")
		m.set_shader_parameter("grain", load("res://story/art/grain.png"))
		m.set_shader_parameter("ink", 0.0)
		pic.material = m
		_strip.add_child(pic)
		_pics.append(pic)
		_drawn.append(0.0)
	_drawn.append(0.0)
	for i in pages.size() + int(titled):
		var words := Control.new()
		words.position.x = PITCH * i
		_strip.add_child(words)
		words.draw.connect(_draw_title.bind(words) if i == pages.size() else _draw_words.bind(words, i))
		_words.append(words)
	if titled:
		for file: String in ["end"] if record else ["title", "title_cut"]:
			var one := TextureRect.new()
			one.texture = load("res://story/art/%s.png" % file)
			one.position = Vector2(PITCH * pages.size() - LOGO.x / 2, 34)
			var m := ShaderMaterial.new()
			m.shader = load("res://story/title.gdshader")
			m.set_shader_parameter("order", load("res://story/art/%s_order.png" % file))
			m.set_shader_parameter("ink", 0.0)
			m.set_shader_parameter("cut", 0.0)
			m.set_shader_parameter("gap", 5.0 if file == "title" else 0.0)
			if file == "end":
				one.scale = Vector2.ONE * 0.66
				one.position = Vector2(PITCH * pages.size() - LOGO.x * 0.33, 58)
			one.material = m
			_strip.add_child(one)
			_logo.append(one)
		_strip.move_child(_words[-1], -1) # 인장과 번쩍임은 그 위에
	for i in 2:
		var roll := TextureRect.new()
		roll.texture = paper
		roll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		roll.size = Vector2(ROLL, PAPER.y + 8)
		roll.material = ShaderMaterial.new()
		roll.material.shader = load("res://story/roll.gdshader")
		add_child(roll)
		_rolls.append(roll)
	add_child(_front)
	_front.draw.connect(_draw_front)
	Game.sfx("scroll", -4.0)
	var t := create_tween()
	t.tween_interval(0.35)
	t.tween_property(self, "_open", 1.0, 1.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


func _process(delta: float) -> void:
	_age += delta
	if _open >= 0.98 and not _closing and not (_swap and _swap.is_running()):
		if _drawn[page] == 0.0 and page < pages.size():
			Game.sfx("brush", -9.0, 0.1)
		_drawn[page] = minf(1.0, _drawn[page] + delta / (2.3 if page < pages.size() else 3.6))
		if _drawn[page] > 0.3:
			_wrote += delta * 17.0
	for i in _pics.size():
		_pics[i].material.set_shader_parameter("ink", _drawn[i])
	if titled:
		_write_logo(delta)
	# 놓기: 가운데에서 양쪽으로 펼쳐진다
	var half := (size.x / 2 - 112.0) * _open + ROLL / 2
	var top := (size.y - PAPER.y) / 2 - 8 + sin(_age * 0.7) * 2.0
	_window.position = Vector2(size.x / 2 - half, top)
	_window.size = Vector2(half * 2, PAPER.y)
	_strip.position.x = half - _at * PITCH
	_strip.position.y = 0.0
	if _slashed >= 0.0 and _slashed < 0.4: # 칼이 지나간 순간 종이가 떨린다
		_strip.position += Vector2(sin(_slashed * 95), cos(_slashed * 80)) * 13 * pow(1 - _slashed / 0.4, 2)
	for i in 2:
		var d := i * 2 - 1
		_rolls[i].position = Vector2(size.x / 2 + d * half - ROLL / 2, top - 4)
		_rolls[i].material.set_shader_parameter("turn", (_at * PITCH + d * half) / PAPER.x)
	queue_redraw()
	for w in _words:
		w.queue_redraw()
	_front.queue_redraw()


## 제목: 획마다 붓 소리가 나고, 다 쓰면 칼이 지나가며 글자가 어긋난다
func _write_logo(delta: float) -> void:
	var u: float = _drawn[pages.size()]
	var pen := clampf(u / WRITE, 0, 1)
	var blade := clampf((u - WRITE - 0.05) / 0.045, 0, 1)
	_logo[0].material.set_shader_parameter("ink", pen)
	if record:
		while _struck < ENDS.size() and u > 0.0 and pen >= ENDS[_struck]:
			_struck += 1
			if pen < 1.0:
				Game.sfx("brush", -8.0, 0.18, 1.5)
		return
	_logo[0].material.set_shader_parameter("cut", 1.0 - pow(1.0 - blade, 3))
	_logo[1].material.set_shader_parameter("ink", blade)
	while _struck < STROKES.size() and u > 0.0 and pen >= STROKES[_struck]:
		_struck += 1
		if pen < 1.0:
			Game.sfx("brush", -8.0, 0.18, 1.5 if _struck < 9 else 2.0)
	if blade > 0.0:
		if _slashed < 0.0:
			_slashed = 0.0
			Game.sfx("slice", 2.0, 0.0, 0.8)
			Game.sfx("hit_big", -3.0, 0.0)
		_slashed += delta


## 넘기기. 아직 그리는 중이면 그 장면을 바로 다 그린다
func next() -> void:
	if _closing or _open < 0.98 or _swap and _swap.is_running():
		return
	if _drawn[page] < 1.0 or page < pages.size() and _wrote < pages[page][1].length():
		_drawn[page] = 1.0
		_wrote = 999.0
		return
	if page >= pages.size() - int(not titled):
		close()
		return
	page += 1
	_wrote = 0.0
	Game.sfx("scroll", -6.0, 0.05)
	_swap = create_tween()
	_swap.tween_property(self, "_at", float(page), 1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


## 두루마리를 도로 만다
func close() -> void:
	if _closing:
		return
	_closing = true
	Game.sfx("scroll", -5.0, 0.0, 1.15)
	var t := create_tween()
	t.tween_property(self, "_open", 0.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(0.15)
	t.tween_callback(finished.emit)


func _draw() -> void: # 어두운 방과 촛불 빛, 종이 그림자
	draw_rect(Rect2(Vector2.ZERO, size), Color("150c10"))
	var warm := 1.0 + 0.03 * sin(_age * 7.0) + 0.02 * sin(_age * 11.3)
	for i in 14:
		draw_circle(size / 2, (size.x * 0.62 - i * 74) * warm, Color(0.95, 0.52, 0.2, 0.018))
	var r := Rect2(_window.position, _window.size)
	for i in 8:
		draw_rect(Rect2(r.position + Vector2(-10, 16), r.size + Vector2(20, 0)).grow(28 - i * 4), Color(0, 0, 0, 0.06))


func _draw_words(on: Control, i: int) -> void: # 붓글씨: 한 글자씩 배어 나온다
	if i > page:
		return
	var n := _wrote if i == page else 999.0
	var lines: PackedStringArray = pages[i][1].split("\n")
	for j in lines.size():
		var x := -_hand.get_string_size(lines[j], HORIZONTAL_ALIGNMENT_LEFT, -1, PX).x / 2
		for c in lines[j]:
			var a := clampf(n / 2.0, 0.0, 1.0)
			if a > 0.0:
				on.draw_string(_hand, Vector2(x, 724 + j * 62), c, HORIZONTAL_ALIGNMENT_LEFT, -1, PX, Color(INK, a * 0.94))
			n -= 1.0
			x += _hand.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, PX).x


func _draw_title(on: Control) -> void: # 칼이 지나가는 번쩍임과 인장
	if record:
		_draw_record(on)
		return
	if _slashed >= 0.0 and _slashed < 0.22:
		var f := 1.0 - _slashed / 0.22
		var from := Vector2(70, 486 + 34) - Vector2(LOGO.x / 2, 0)
		var to := Vector2(1586, 6 + 34) - Vector2(LOGO.x / 2, 0)
		var n := (to - from).normalized().orthogonal()
		for w: Array in [[46.0, 0.35], [20.0, 0.8], [8.0, 1.0]]:
			on.draw_colored_polygon(PackedVector2Array([from - (to - from) * 0.06, from.lerp(to, 0.5) + n * w[0] * f, to + (to - from) * 0.06, from.lerp(to, 0.5) - n * w[0] * f]), Color(1, 0.98, 0.9, w[1] * f))
	var k := clampf((_drawn[pages.size()] - 0.93) * 18.0, 0, 1)
	if k <= 0.0:
		return
	_seal(on, Vector2(676, 700), k, false)


## 붉은 인장. 이야기가 끝나면 눈을 감고 있다
func _seal(on: Control, at: Vector2, k: float, shut: bool) -> void:
	on.draw_set_transform(at, -0.07, Vector2.ONE * (1.9 - 0.9 * k) * 0.72)
	var red := Color("a8261c", 0.9 * k)
	on.draw_rect(Rect2(-56, -56, 112, 112), red)
	if shut:
		var line := PackedVector2Array()
		for i in 13:
			line.append(Vector2(-36 + 6 * i, 14 * sin(PI * i / 12.0) - 6))
		on.draw_polyline(line, Color("ecd3a2", k), 8.0, true)
		for i in 5:
			on.draw_line(line[2 + i * 2], line[2 + i * 2] + Vector2((i - 2) * 6, 20), Color("ecd3a2", k), 6.0, true)
		on.draw_set_transform(Vector2.ZERO)
		return
	var lid := PackedVector2Array()
	for i in 24:
		lid.append(Vector2(-42 + 84 * i / 24.0, -30 * sin(PI * i / 24.0)))
	for i in 24:
		lid.append(Vector2(42 - 84 * i / 24.0, 30 * sin(PI * i / 24.0)))
	on.draw_colored_polygon(lid, Color("ecd3a2", k))
	on.draw_circle(Vector2.ZERO, 21, red)
	on.draw_circle(Vector2.ZERO, 8, Color("ecd3a2", k))


## 끝 글자 아래에 이번 판의 기록을 한 줄씩 적는다
func _draw_record(on: Control) -> void:
	var u: float = _drawn[pages.size()]
	for i in record.size():
		var a := clampf((u - 0.8 - i * 0.055) * 14.0, 0, 1)
		var y := 572.0 + i * 66
		var name_wide := _hand.get_string_size(record[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
		on.draw_string(_hand, Vector2(-70 - name_wide, y), record[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color("7a4a34", a))
		on.draw_circle(Vector2(-35, y - 12), 4.0, Color("a8261c", a))
		on.draw_string(_hand, Vector2(0, y + 2), record[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Color(INK, a))
	var k := clampf((u - 0.955) * 26.0, 0, 1)
	if k > 0.0:
		_seal(on, Vector2(330, 430), k, true)


func _draw_front() -> void: # 말이의 그림자와 나무 손잡이, 안내
	for i in 2:
		var d := i * 2 - 1
		var x := _rolls[i].position.x + ROLL / 2
		var top := _rolls[i].position.y
		for j in 9:
			var w := (72.0 - j * 7) * minf(1.0, _open * 3.0)
			_front.draw_rect(Rect2(x - d * ROLL / 2 - (w if d > 0 else 0.0), top + 22, w, PAPER.y - 36), Color(0.12, 0.04, 0.02, 0.045))
		for e: float in [top + 6, top + PAPER.y + 2]:
			var o := -1.0 if e < size.y / 2 else 1.0
			for q: Array in [[62.0, 0.0, 16.0, "7a3f22"], [40.0, 16.0, 14.0, "9a5a30"], [54.0, 30.0, 13.0, "7a3f22"], [30.0, 43.0, 10.0, "c79a4a"]]:
				var y: float = e + o * q[1] - (q[2] if o < 0 else 0.0)
				_front.draw_rect(Rect2(x - q[0] / 2 - 4, y - 3, q[0] + 8, q[2] + 6), Color("22100c"))
				_front.draw_rect(Rect2(x - q[0] / 2, y, q[0], q[2]), Color(q[3]))
				_front.draw_rect(Rect2(x - q[0] * 0.32, y, q[0] * 0.2, q[2]), Color(1, 0.9, 0.7, 0.28))
	if _open < 0.98 or _closing:
		return
	var f := Game.font
	var skip := "Esc  건너뛰기"
	if not Game.touch: # 휴대폰에서는 단추가 따로 있다(core/touch.gd)
		_front.draw_string(f, Vector2(size.x - f.get_string_size(skip, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x - 40, size.y - 26), skip, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1, 0.9, 0.75, 0.5))
	if _drawn[page] >= 1.0 and (page >= pages.size() or _wrote >= pages[page][1].length()) and not (_swap and _swap.is_running()):
		var go := "%s  %s" % ["화면을 두드려" if Game.touch else Game.key_text("attack"), ("마을로 돌아가기" if record else "시작하기") if page >= pages.size() else "다음" if titled or page < pages.size() - 1 else "닫기"]
		_front.draw_string(f, Vector2(size.x / 2 - f.get_string_size(go, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x / 2, size.y - 24), go, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(1, 0.9, 0.75, 0.62 + 0.3 * sin(_age * 4.0)))
