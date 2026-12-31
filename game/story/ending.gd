class_name Ending
extends Control
## 실전의 마왕을 처음 쓰러뜨렸을 때. 위아래 검은 띠를 두르고, 마왕의 눈이 화면 가득 비쳤다가 천천히 감긴다.
## 감긴 틈에서 새어 나온 빛이 화면을 채우면 알현실에 아침이 밝는다. 차례는 main.gd의 ending이 정한다. Esc로 두루마리까지 건너뛴다

const OL := Color("1c0614")
const SKIN := Color("4c1230")
const SHUT := 4.7 ## 눈이 다 감기는 때

var over := false
var _t := -1.0 ## 눈을 비추기 시작한 뒤 흐른 시간. 음수면 비추지 않는다
var _bars := 0.0
var _light := 0.0 ## 화면을 채운 빛
var _heard := {}
var _self: Texture2D = load("res://story/art/wake.png")
var _streaks: Array[Vector3] = [] ## 홍채의 결 [각도, 안쪽, 바깥쪽]


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	for i in 90:
		_streaks.append(Vector3(TAU * i / 90 + randf_range(-0.02, 0.02), randf_range(0.42, 0.6), randf_range(0.74, 0.96)))


func skip() -> void:
	over = true


## 그만큼 기다린다. 건너뛰면 바로 끝난다
func rest(seconds: float) -> void:
	while seconds > 0.0 and not over:
		await get_tree().process_frame
		seconds -= get_process_delta_time()


## 마왕의 눈을 비춘다. 빛이 화면을 다 채우면 끝난다
func look() -> void:
	_t = 0.0
	while _t < SHUT + 1.9 and not over:
		await get_tree().process_frame
	_t = -1.0
	_light = 1.0


func _once(what: String, at: float, volume: float, pitch := 1.0) -> void:
	if _t >= at and not _heard.has("%s%s" % [what, at]):
		_heard["%s%s" % [what, at]] = true
		Game.sfx(what, volume, 0.0, pitch)


func _process(delta: float) -> void:
	_bars = move_toward(_bars, 1.0, delta * 2.0)
	if _t >= 0.0:
		_t += delta
		_once("thump", 0.05, 0.0, 0.7)
		_once("thump", 1.0, -3.0, 0.62)
		_once("thump", 2.0, -6.0, 0.56)
		_once("thump", 3.2, -9.0, 0.5)
		_once("land", SHUT, -2.0, 0.55)
		_once("heal", SHUT + 0.5, -4.0, 0.6)
		_light = pow(clampf((_t - SHUT - 0.5) / 1.3, 0, 1), 2.4)
	else:
		_light = move_toward(_light, 0.0, delta / 1.5)
	queue_redraw()


## 눈이 뜨인 정도: 버티다가 감긴다
func _lid() -> float:
	var u := 1.0 - 0.5 * smoothstep(1.7, 2.1, _t) + 0.32 * smoothstep(2.3, 2.6, _t)
	u -= 0.36 * smoothstep(3.0, 3.6, _t)
	u -= 0.46 * smoothstep(3.75, SHUT, _t)
	return clampf(u + 0.012 * sin(_t * 31.0) * (1.0 - smoothstep(3.6, SHUT, _t)), 0.0, 1.0)


func _draw() -> void:
	if _t >= 0.0:
		_draw_eye()
	if _light > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.95, 0.82, _light))
	var h := 92.0 * ease(_bars, -2.0)
	draw_rect(Rect2(0, 0, size.x, h), Color("0c0610"))
	draw_rect(Rect2(0, size.y - h, size.x, h), Color("0c0610"))


## 눈꺼풀의 가장자리. d 위 -1 · 아래 1
func _rim(d: float, open: float, half: Vector2, c: Vector2) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in 49:
		var u := i / 24.0 - 1.0
		var arc := pow(cos(u * PI / 2), 0.72)
		var shut := 96.0 * arc # 다 감기면 두 눈꺼풀이 아래로 처진 한 줄에서 만난다
		line.append(c + Vector2(u * half.x, lerpf(shut, d * half.y * arc, open if d < 0 else 0.25 + 0.75 * open)) if d < 0 else c + Vector2(u * half.x, lerpf(shut, half.y * arc, open)))
	return line


func _draw_eye() -> void:
	var c := size / 2 + Vector2(0, 10)
	var half := Vector2(880, 400)
	var open := _lid()
	var fade := smoothstep(1.4, SHUT - 0.4, _t) # 힘이 빠지는 정도
	draw_rect(Rect2(Vector2.ZERO, size), SKIN)
	_ellipse(c, half, Color("fff1ea").lerp(Color("d8c6cc"), fade * 0.6))
	for i in 18: # 핏발
		var a := TAU * i / 18.0 + 0.12 * sin(i * 5.0)
		var from := c + Vector2(cos(a), sin(a)) * half * 0.98
		var line := PackedVector2Array([from])
		for k in 5:
			line.append(from.lerp(c, 0.09 * (k + 1)) + Vector2(sin(i * 3.1 + k * 2.3), cos(i * 1.7 + k * 1.9)) * 15)
		draw_polyline(line, Color("d8304a", 0.75 - 0.45 * fade), 5.0 - 2.0 * (i % 2), true)
	# 홍채: 처음에는 흔들리다가 니유를 바라본다
	var calm := smoothstep(0.7, 1.3, _t)
	var at := c + Vector2(sin(_t * 23.0) * 46 + sin(_t * 9.0) * 90, cos(_t * 17.0) * 26) * (1.0 - calm) + Vector2(0, 60 * smoothstep(3.0, SHUT, _t))
	var r := 330.0
	var red := Color("f0263c").lerp(Color("8a5a66"), fade * 0.8)
	draw_circle(at, r + 12, OL, true, -1.0, true)
	draw_circle(at, r, red.darkened(0.35), true, -1.0, true)
	draw_circle(at, r * 0.86, red, true, -1.0, true)
	draw_circle(at, r * 0.6, red.lerp(Color("ffb03a"), 0.4 * (1.0 - fade)), true, -1.0, true)
	for s in _streaks:
		var way := Vector2.from_angle(s.x)
		draw_line(at + way * r * s.y, at + way * r * s.z, Color(red.darkened(0.5), 0.55), 5.0, true)
	# 동공: 세로로 찢어졌다가 힘이 빠지며 둥글게 풀린다. 그 안에 니유가 비친다
	var pupil := Vector2(lerpf(44, 196, smoothstep(1.2, 2.5, _t)), lerpf(258, 214, smoothstep(1.2, 2.5, _t)))
	_ellipse(at, pupil, OL)
	var seen := smoothstep(1.7, 2.7, _t)
	if seen > 0.0:
		var tall := 330.0
		var wide := tall * _self.get_width() / _self.get_height()
		draw_texture_rect(_self, Rect2(at.x - wide / 2, at.y - tall / 2 + 6, wide, tall), false, Color(1.0, 0.62, 0.6, 0.72 * seen))
	_ellipse(at + Vector2(-128, -138), Vector2(64, 48), Color(1, 1, 1, 0.95 - 0.55 * fade))
	_ellipse(at + Vector2(118, 132), Vector2(26, 20), Color(1, 1, 1, 0.7 - 0.5 * fade))
	# 눈꺼풀: 위아래에서 덮는다
	var up := _rim(-1, open, half, c)
	var low := _rim(1, pow(open, 0.6), half, c)
	for side in 2:
		var line := up if side == 0 else low
		var edge := -20.0 if side == 0 else size.y + 20.0
		for i in line.size() - 1:
			draw_colored_polygon(PackedVector2Array([Vector2(line[i].x - 0.5, edge), Vector2(line[i + 1].x + 0.5, edge), line[i + 1] + Vector2(0.5, 0), line[i] - Vector2(0.5, 0)]), SKIN)
		for k in 4: # 눈꺼풀의 주름
			var fold := PackedVector2Array()
			for p in line:
				fold.append(p + Vector2(0, (-1 if side == 0 else 1) * (52 + k * 62.0) * (0.35 + 0.65 * cos((p.x - c.x) / half.x * PI / 2))))
			draw_polyline(fold, Color(OL, 0.5 - 0.1 * k), 9.0 - k * 1.6, true)
	draw_polyline(low, OL, 20.0, true)
	draw_polyline(up, OL, 34.0, true)
	for i in 13: # 속눈썹
		var u := (i - 6) / 6.6
		var root := up[clampi(int((u + 1) * 24), 0, 48)]
		var way := Vector2(u * 0.95, lerpf(1.0, -0.75, smoothstep(0.1, 0.75, open))).normalized()
		var side := way.orthogonal() * 13
		draw_colored_polygon(PackedVector2Array([root - side, root + side, root + way * (120 - 34 * absf(u))]), OL)
	# 감긴 틈으로 새어 나오는 빛
	var glow := smoothstep(SHUT + 0.25, SHUT + 1.2, _t)
	if glow > 0.0:
		for w: Array in [[150.0, 0.10], [84.0, 0.2], [40.0, 0.5], [16.0, 1.0]]:
			var ray := PackedVector2Array()
			for side: float in [-1, 1]:
				for i in up.size():
					var j := i if side < 0 else up.size() - 1 - i
					ray.append(up[j] + Vector2(0, side * w[0] * (0.3 + glow * 1.5) * cos((j / 24.0 - 1.0) * PI / 2) + side * 0.5))
			draw_colored_polygon(ray, Color(1.0, 0.86, 0.55, w[1] * glow))


func _ellipse(at: Vector2, half: Vector2, color: Color) -> void:
	draw_set_transform(at, 0, Vector2(1, half.y / half.x))
	draw_circle(Vector2.ZERO, half.x, color, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
