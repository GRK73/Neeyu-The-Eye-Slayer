class_name Fx
extends Node2D
## 한 번 보이고 사라지는 효과를 한 노드에서 모두 그린다: 별·방울·먼지·숫자.

var _drops: Array[Dictionary] = []
var _marks: Array[Dictionary] = []
var _star: Texture2D = load("res://mobs/art/shot_star.png")
var _puff: Texture2D = load("res://mobs/art/shot_puff.png")
var _boom: Texture2D = load("res://mobs/art/shot_boom.png")
const LINE := Color("2a0e28")


func _init() -> void:
	z_index = 20


func clear() -> void:
	_drops.clear()
	_marks.clear()


func star(at: Vector2, size := 0.6, color := Color.WHITE) -> void:
	_marks.append({k = "tex", tex = _star, at = at, size = size, color = color, turn = randf() * TAU, t = 0.03, life = 0.16})


## 닿은 자리를 가르는 빛줄기. toward는 때린 방향
func cut(at: Vector2, toward: Vector2, size: float, color: Color) -> void:
	_marks.append({k = "cut", at = at, turn = toward.angle() + randf_range(-0.3, 0.3), size = size, c = color, t = 0.0, life = 0.15})
	for i in int(4 + 5 * size):
		var v := toward.normalized().rotated(randf_range(-0.55, 0.55)) * randf_range(420, 980) * (0.6 + 0.4 * size)
		_marks.append({k = "spark", at = at, v = v, c = color, w = randf_range(3, 6.5), t = 0.0, life = randf_range(0.12, 0.26)})


## 묵직한 한 방에 퍼지는 고리
func shock(at: Vector2, size := 1.0) -> void:
	_marks.append({k = "shock", at = at, size = size, t = 0.0, life = 0.22})


## 눈 깜짝할 새 지나간 길. 두 끝이 가는 빛줄기
func slit(from: Vector2, to: Vector2) -> void:
	_marks.append({k = "slit", at = from, to = to, t = 0.0, life = 0.28})


## 총구에서 뿜는 불꽃
func muzzle(at: Vector2, toward: Vector2, size: float) -> void:
	_marks.append({k = "muzzle", at = at, turn = toward.angle(), size = size, t = 0.0, life = 0.1})
	for i in int(5 * size):
		var v := toward.rotated(randf_range(-0.5, 0.5)) * randf_range(300, 900)
		_marks.append({k = "spark", at = at, v = v, c = _pale() if Game.level > 0 else Color("ffd23a"), w = randf_range(3, 6), t = 0.0, life = randf_range(0.1, 0.24)})


## 네모별 하나가 반짝 떠올랐다 사라진다
func twinkle(at: Vector2, color: Color, size := 1.0, v := Vector2(0, -26)) -> void:
	_marks.append({k = "twinkle", at = at, v = v, c = color, size = size, turn = randf() * 0.5, t = 0.0, life = randf_range(0.35, 0.6)})


func boom(at: Vector2) -> void:
	_marks.append({k = "tex", tex = _boom, at = at, size = 0.92, color = Color.WHITE, turn = 0.0, t = 0.0, life = 0.34})
	burst(at, Color("ff9a1f"), 26)
	puff(at + Vector2(0, 40), 1.6)


## 찌른 줄기의 짙은 색과 옅은 색. 강화하면 단계의 빛깔이 된다
func _deep() -> Color:
	return Weapons.glow().darkened(0.12) if Game.level > 0 else Color("05bff5")


func _pale() -> Color:
	return Weapons.glow().lerp(Color.WHITE, 0.55) if Game.level > 0 else Color("b9f0ff")


func ring(at: Vector2) -> void:
	_marks.append({k = "ring", at = at, t = 0.0, life = 0.26})


## 찌르는 순간의 하얀 줄기
func thrust(at: Vector2, toward: Vector2, length: float) -> void:
	_marks.append({k = "thrust", at = at, turn = toward.angle(), len = length, t = 0.0, life = 0.16})


func slam(at: Vector2) -> void:
	puff(at, 1.4)
	_marks.append({k = "tex", tex = _star, at = at + Vector2(0, -8), size = 1.25, color = Color("ffe14a"), turn = 0.2, t = 0.0, life = 0.16})
	for i in 9:
		_drops.append({at = at + Vector2(randf_range(-50, 50), -4), v = Vector2(randf_range(-260, 260), randf_range(-620, -260)), r = randf_range(4, 8), c = Color("6b5080"), t = 0.0, life = randf_range(0.45, 0.8)})


func puff(at: Vector2, size := 1.0) -> void:
	for d: int in [-1, 1]:
		_marks.append({k = "puff", at = at + Vector2(d * 12 * size, -7 * size), dir = d, size = size, t = 0.0, life = 0.32 + 0.1 * size})


func streaks(at: Vector2, dir: int) -> void:
	var colors := ["ff5a5a", "ffb84d", "fff07a", "7ee88a", "6fc8ff", "c58bff"]
	for i in 6:
		_marks.append({k = "streak", at = at + Vector2(-dir * randf_range(0, 30), -50 + i * 20), dir = dir, c = Color(colors[i]), len = randf_range(120, 210), t = -0.012 * absf(i - 2.5), life = 0.26})


## 단번에 지나간 길에 남는 빛줄기
func rush(from: Vector2, to_x: float) -> void:
	_marks.append({k = "rush", at = from, len = to_x - from.x, t = 0.0, life = 0.3})
	for i in 14:
		var u := randf()
		_marks.append({k = "spark", at = Vector2(lerpf(from.x, to_x, u), from.y + randf_range(-46, 40)), v = Vector2(signf(to_x - from.x) * randf_range(500, 1100), 0), c = _pale(), w = randf_range(3, 6), t = 0.0, life = randf_range(0.14, 0.3)})


## 내리꽂는 동안 위로 남는 줄기
func plunge(at: Vector2) -> void:
	for i in 2:
		_marks.append({k = "plunge", at = at + Vector2(randf_range(-46, 46), randf_range(-30, 40)), len = randf_range(90, 190), w = randf_range(3, 8), t = 0.0, life = 0.16})


func burst(at: Vector2, color: Color, count: int, toward := Vector2.ZERO) -> void:
	for i in count:
		var v := Vector2.from_angle(randf() * TAU) * randf_range(90, 380) + toward * 300
		_drops.append({at = at, v = v, r = randf_range(3, 8.5), c = color, t = 0.0, life = randf_range(0.3, 0.65)})


func number(at: Vector2, value: float, color: Color, size := 1.0) -> void:
	_marks.append({k = "num", at = at, text = str(roundi(value)), c = color, size = size, vx = randf_range(-40, 40), t = 0.0, life = 0.62})


func say(at: Vector2, text: String, color := Color.WHITE) -> void:
	_marks.append({k = "num", at = at, text = text, c = color, size = 1.0, vx = 0.0, t = 0.0, life = 1.3})


func _process(delta: float) -> void:
	for d in _drops:
		d.t += delta
		d.v.y += 1300 * delta
		d.at += d.v * delta
	for m in _marks:
		m.t += delta
	_drops = _drops.filter(func(d: Dictionary) -> bool: return d.t < d.life)
	_marks = _marks.filter(func(m: Dictionary) -> bool: return m.t < m.life)
	queue_redraw()


func _draw() -> void:
	for d in _drops:
		draw_circle(d.at, d.r * (1 - d.t / d.life * 0.7) + 2.2, LINE)
	for d in _drops:
		draw_circle(d.at, d.r * (1 - d.t / d.life * 0.7), d.c)
	for m in _marks:
		if m.t < 0:
			continue
		var u: float = m.t / m.life
		match m.k:
			"tex":
				var s: float = m.size * (0.55 + 0.6 * ease(u, 0.3))
				draw_set_transform(m.at, m.turn, Vector2.ONE * s)
				draw_texture(m.tex, -m.tex.get_size() / 2, Color(m.color, 1 - u * u * u))
			"puff":
				var s: float = m.size * (0.35 + 0.45 * ease(u, 0.4))
				draw_set_transform(m.at + Vector2(m.dir * 46 * m.size * ease(u, 0.35), -12 * u * m.size), 0, Vector2(s * m.dir, s))
				draw_texture(_puff, -_puff.get_size() / 2, Color(1, 1, 1, (1 - u) * 0.9))
			"ring":
				draw_set_transform(m.at, 0, Vector2(1, 0.32))
				draw_arc(Vector2.ZERO, 14 + 46 * ease(u, 0.4), 0, TAU, 32, Color(1, 1, 1, 1 - u), 9 * (1 - u) + 1)
			"thrust":
				draw_set_transform(m.at, m.turn, Vector2.ONE)
				var tip: float = m.len * (0.75 + 0.35 * ease(u, 0.3))
				var back := tip * u * 0.8
				for q: Array in [[24, _deep()], [15, _pale()], [7, Color.WHITE]]:
					var w: float = q[0] * (1 - u)
					draw_colored_polygon(PackedVector2Array([Vector2(back, 0), Vector2(lerpf(back, tip, 0.72), -w), Vector2(tip, 0), Vector2(lerpf(back, tip, 0.72), w)]), Color(q[1], 1 - u * 0.6))
			"rush":
				draw_set_transform(m.at)
				for q: Array in [[34, LINE], [27, _deep()], [17, _pale()], [8, Color.WHITE]]:
					var w: float = q[0] * pow(1 - u, 1.6)
					draw_colored_polygon(PackedVector2Array([Vector2(m.len * u * 0.5, 0), Vector2(m.len * 0.82, -w), Vector2(m.len, 0), Vector2(m.len * 0.82, w)]), Color(q[1], 1 - u * 0.5))
			"streak":
				draw_set_transform(m.at)
				var tail: float = m.len * (1 - u)
				draw_line(Vector2(m.dir * 150 * u, 0), Vector2(m.dir * 150 * u - m.dir * tail, 0), Color(m.c, 1 - u), 9 * (1 - u) + 2)
			"cut":
				var long: float = m.size * 150 * (0.8 + 0.35 * ease(u, 0.3))
				var wide: float = m.size * 15 * (1 - u)
				draw_set_transform(m.at, m.turn)
				for q: Array in [[1.0, LINE, 6.0], [1.0, m.c, 0.0], [0.86, Color.WHITE, -wide * 0.45]]:
					var y: float = wide + q[2] * (1 - u)
					draw_colored_polygon(PackedVector2Array([Vector2(-long * q[0], 0), Vector2(0, -y), Vector2(long * q[0], 0), Vector2(0, y)]), q[1])
			"slit":
				draw_set_transform(m.at, (m.to - m.at).angle())
				var far: float = (m.to - m.at).length()
				for q: Array in [[13, LINE], [9, _deep()], [4, Color.WHITE]]:
					var w: float = q[0] * (1 - u)
					draw_colored_polygon(PackedVector2Array([Vector2(far * u * 0.6, 0), Vector2(far * 0.6, -w), Vector2(far, 0), Vector2(far * 0.6, w)]), q[1])
			"muzzle":
				draw_set_transform(m.at, m.turn)
				for q: Array in [[1.12, LINE], [1.0, _deep() if Game.level > 0 else Color("ff9a1f")], [0.78, Color("ffe14a")], [0.5, Color.WHITE]]:
					var e := PackedVector2Array()
					for i in 14:
						var a := lerpf(-1.25, 1.25, i / 13.0)
						e.append(Vector2.from_angle(a) * m.size * q[0] * (1 - u * 0.6) * ((112 * cos(a) + 18) if i % 2 else 34.0))
					e.append(Vector2(-10, 0) * q[0])
					draw_colored_polygon(e, q[1])
			"twinkle":
				draw_set_transform(m.at + m.v * m.life * ease(u, 0.5), m.turn)
				var big: float = 15 * m.size * sin(PI * minf(u * 1.15, 1.0))
				for q: Array in [[big + 3, LINE], [big, m.c], [big * 0.5, Color.WHITE]]:
					var e := PackedVector2Array()
					for i in 8:
						e.append(Vector2.from_angle(i * TAU / 8) * (q[0] if i % 2 == 0 else q[0] * 0.34))
					if big > 1.0:
						draw_colored_polygon(e, q[1])
			"spark":
				draw_set_transform(Vector2.ZERO)
				var head: Vector2 = m.at + m.v * (m.life * ease(u, 0.45))
				draw_line(head, head - m.v * 0.05 * (1 - u), LINE, m.w * (1 - u) + 4)
				draw_line(head, head - m.v * 0.05 * (1 - u), m.c, m.w * (1 - u) + 0.5)
			"shock":
				draw_set_transform(m.at)
				draw_arc(Vector2.ZERO, (30 + 120 * ease(u, 0.35)) * m.size, 0, TAU, 48, Color(1, 1, 1, 0.65 * (1 - u)), 11 * (1 - u) * m.size + 1)
			"plunge":
				draw_set_transform(m.at)
				draw_colored_polygon(PackedVector2Array([Vector2(-m.w / 2, 0), Vector2(0, -m.len * (1 - u * 0.5)), Vector2(m.w / 2, 0)]), Color(Color("fff3c8"), 0.8 * (1 - u)))
			"num":
				var big: float = m.size * (1 + 0.7 * pow(1 - minf(u * 5, 1), 2))
				draw_set_transform(m.at + Vector2(m.vx * u, -46 * ease(u, 0.4)), 0, Vector2.ONE * big)
				var w: float = Game.font.get_string_size(m.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
				var a := minf(1, (1 - u) * 3)
				draw_string_outline(Game.font, Vector2(-w / 2, 0), m.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 10, Color(LINE, a))
				draw_string(Game.font, Vector2(-w / 2, 0), m.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(m.c, a))
	draw_set_transform(Vector2.ZERO)
