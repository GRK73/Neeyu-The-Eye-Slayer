class_name Flood
extends Node2D
## 안전한 자리만 빼고 방 전체를 덮는 공격. 빛나는 자리 안에 들어가 있으면 맞지 않는다.
## 덮는 시간이 돌진의 무적보다 길어서 돌진만으로는 넘길 수 없다.

const FADE := 0.32 ## 끝나고 걷히는 시간

var spots: Array = [] ## 안전한 자리의 가운데 x
var wide := 180.0
var drift := 0.0 ## 덮는 동안 안전한 자리가 움직이는 속도(px/초). 벽에서 되돌아온다
var wait := 1.3
var live := 0.5
var damage := 24.0
var by: Mob
var color := Color("5fe0ff")
var style := "keys" ## keys 쏟아지는 열쇠 · gate 떨어지는 성문 · dark 눈이 뜨는 어둠 · fire 불길
var floor_y := 1024.0
var rain := false ## 덮는 동안 불덩이가 쏟아지는 모습
var _age := 0.0
var _on := false
var _next := 0.0


static func start(set_up: Dictionary) -> Flood:
	var f := Flood.new()
	for key: String in set_up:
		f.set(key, set_up[key])
	Game.main.room.add_child(f)
	return f


## 니유가 걸어서 닿을 만한 곳에 서로 떨어진 자리를 count개 고른다
static func pick(count: int, width: float, reach := 430.0) -> Array:
	var room := Game.main.room.width()
	var px := Game.main.player.position.x
	var first := clampf(px + [-1.0, 1.0].pick_random() * randf_range(reach * 0.45, reach), 170 + width / 2, room - 170 - width / 2)
	if absf(first - px) < reach * 0.35: # 벽 쪽이라 막혔으면 반대쪽
		first = px + signf(room / 2 - px) * randf_range(reach * 0.5, reach)
	var out := [first]
	for i in 40:
		if out.size() >= count:
			break
		var x := randf_range(170 + width / 2, room - 170 - width / 2)
		if out.all(func(o: float) -> bool: return absf(o - x) > width * 1.9) and absf(x - px) > width * 0.6:
			out.append(x)
	return out


func _ready() -> void:
	add_to_group("dangers")
	if by is Boss:
		wait /= (by as Boss).pace()
	z_index = -1 # 니유와 보스를 가리지 않는다
	if by is Boss:
		floor_y = by._ground.y
	Game.sfx("warn", -4.0, 0.02)


func safe(x: float) -> bool:
	return spots.any(func(s: float) -> bool: return absf(s - x) < wide / 2)


func _physics_process(delta: float) -> void:
	_age += delta
	var p := Game.main.player
	if _age >= wait and not _on:
		_on = true
		Game.sfx({keys = "stab", gate = "slam", dark = "roar", fire = "boom"}[style], 0.0)
		if style in ["keys", "gate"]:
			Game.sfx("boom", -6.0)
		Game.shake(1.0 if style == "gate" else 0.7)
		for i in 9 if style != "dark" else 0: # 흙먼지
			var x := p.position.x + (i - 4) * 210.0
			if absf(x - _nearest(x)) > wide / 2 + 20 and x > 0 and x < Game.main.room.width():
				Game.main.fx.puff(Vector2(x, floor_y), 1.5)
	if style == "gate" and not _on and int(_age / wait * 5) != int((_age - delta) / wait * 5): # 한 칸씩 철컥
		Game.sfx("clang", -7.0, 0.02, 0.6)
		Game.shake(0.25)
	if style == "keys" and not _on and int(_age * 9) != int((_age - delta) * 9) and _age < wait * 0.5:
		Game.sfx("clang", -16.0, 0.2, 1.6)
	if _on and _age < wait + live:
		if drift:
			for i in spots.size():
				spots[i] += drift * delta
			if spots.any(func(s: float) -> bool: return s < 170 + wide / 2 and drift < 0 or s > Game.main.room.width() - 170 - wide / 2 and drift > 0):
				drift = -drift
		if not safe(p.position.x):
			var who: Mob = by if is_instance_valid(by) and by.can_be_hit() else null
			p.hurt(damage, who.position.x if who else p.position.x + 1.0)
		if rain and _age >= _next:
			_next = _age + 0.035
			var x := randf_range(150, Game.main.room.width() - 150)
			if absf(x - _nearest(x)) > wide / 2 + 30:
				Shot.fire("fall", Vector2(x, p.position.y - 760), Vector2(-120, 1500), {gravity = 1200.0, size = randf_range(0.4, 0.75), harmless = true, can_cut = false})
	if _age > wait + live + FADE:
		queue_free()
	queue_redraw()


func _nearest(x: float) -> float:
	var best := INF
	for s: float in spots:
		if absf(s - x) < absf(best - x):
			best = s
	return best


# ── 그리기: 화면을 색으로 덮지 않고, 실제로 덮치는 것을 그린다 ──────────

const IRON := Color("2b3358")
const IRON_LIT := Color("46538a")
const GOLD := Color("ffcf3f")
const GOLD_DARK := Color("b07a1c")
const TOP := -260.0 ## 화면 위쪽 끝보다 높은 곳


## 덮는 동안 1, 끝나면 0으로
func _fade() -> float:
	return 1.0 - clampf((_age - wait - live) / FADE, 0, 1)


## 아픈 구간 [왼쪽, 오른쪽] 들
func _spans() -> Array:
	var order := spots.duplicate()
	order.sort()
	var out := []
	var left := 0.0
	for s: float in order:
		if s - wide / 2 > left:
			out.append([left, s - wide / 2])
		left = s + wide / 2
	if left < Game.main.room.width():
		out.append([left, Game.main.room.width()])
	return out


func _draw() -> void:
	var u := clampf(_age / wait, 0, 1)
	if not _on or style == "fire":
		_ground_glow(u)
	match style:
		"keys":
			_draw_keys(u)
		"gate":
			_draw_gate(u)
		"dark":
			_draw_dark(u)
		"fire":
			_draw_fire()
	for s: float in spots:
		_draw_haven(s, u)


## 바닥만 붉게 달아오르고, 화살표가 가까운 안전한 자리 쪽으로 흐른다
func _ground_glow(u: float) -> void:
	var k := 0.5 + 0.5 * sin(_age * (10 + 14 * u))
	for span: Array in _spans():
		var a := Color(1, 0.16, 0.24, (0.3 + 0.4 * u + 0.12 * k) * _fade())
		var high := 90.0 + 80.0 * u
		draw_polygon(PackedVector2Array([Vector2(span[0], floor_y), Vector2(span[1], floor_y), Vector2(span[1], floor_y - high), Vector2(span[0], floor_y - high)]), PackedColorArray([a, a, Color(a, 0), Color(a, 0)]))
		draw_line(Vector2(span[0], floor_y - 3), Vector2(span[1], floor_y - 3), Color(1, 0.45, 0.4, 0.9 * _fade()), 6)
		if _on:
			continue
		var x: float = span[0] + 50
		while x < span[1] - 30:
			var d := signf(_nearest(x) - x)
			var flow := fposmod(_age * 1.6 - x * d / 900.0, 1.0)
			var at := Vector2(x + d * 14 * flow, floor_y - 34)
			var tint := Color(1, 0.86, 0.6, (0.25 + 0.75 * pow(1 - flow, 2)) * minf(_age * 5, 1))
			draw_polyline(PackedVector2Array([at + Vector2(-d * 11, -15), at + Vector2(d * 7, 0), at + Vector2(-d * 11, 15)]), tint, 7)
			x += 92


## 안전한 자리: 돌아치가 솟고 그 안에 빛이 든다. 움직이는 자리와 어둠 속에서는 빛줄기만
func _draw_haven(s: float, u: float) -> void:
	var rise := ease(clampf(_age / 0.28, 0, 1), 0.3) * _fade()
	var half := wide / 2
	var k := 0.5 + 0.5 * sin(_age * 9)
	var lit := Color(0.72, 1, 0.84)
	if style == "keys":
		var h := 250.0 * rise
		var arch: PackedVector2Array = [Vector2(s - half, floor_y)]
		for i in 13:
			var a := PI + PI * i / 12.0
			arch.append(Vector2(s + cos(a) * half, floor_y - h * 0.62 + sin(a) * h * 0.38))
		arch.append(Vector2(s + half, floor_y))
		var glow := PackedColorArray()
		for v: Vector2 in arch:
			glow.append(Color(lit, 0.5 if v.y > floor_y - 5 else 0.16))
		if h > 6:
			draw_polygon(arch, glow)
		draw_polyline(arch, Fx.LINE, 30)
		draw_polyline(arch, Color("7f8bc4"), 20)
		draw_polyline(arch, Color("b9c4f2"), 7)
		for d: float in [-1, 1]: # 기둥 받침
			draw_rect(Rect2(s + d * half - 22, floor_y - 24 * rise, 44, 24 * rise), Fx.LINE)
			draw_rect(Rect2(s + d * half - 16, floor_y - 19 * rise, 32, 19 * rise), GOLD)
		_eye(Vector2(s, floor_y - h - 6), 25 * rise, 1.0, Color("5fe0ff"))
		if _on: # 문이 막아 주는 동안 아치가 번쩍인다
			draw_polyline(arch, Color(1, 1, 1, (0.4 + 0.4 * k) * _fade()), 9)
	else:
		var tall := 620.0
		var a := (0.42 if style != "dark" else 0.55) * rise
		for i in 3:
			var w := half * (1.0 - i * 0.22)
			draw_polygon(PackedVector2Array([Vector2(s - w, floor_y), Vector2(s + w, floor_y), Vector2(s + w * 0.7, floor_y - tall), Vector2(s - w * 0.7, floor_y - tall)]), PackedColorArray([Color(lit, a * 0.5), Color(lit, a * 0.5), Color(lit, 0), Color(lit, 0)]))
		draw_set_transform(Vector2(s, floor_y - 3), 0, Vector2(1, 0.13))
		draw_circle(Vector2.ZERO, half, Color(lit, 0.6 * rise))
		draw_arc(Vector2.ZERO, half, 0, TAU, 40, Color(1, 1, 1, 0.9 * rise), 12)
		draw_set_transform(Vector2.ZERO)
	for i in 6: # 떠오르는 빛 알갱이
		var v := fposmod(_age * 0.7 + i * 0.37, 1.0)
		draw_circle(Vector2(s + sin(i * 2.4) * half * 0.75, floor_y - 200 * v), 5 * (1 - v), Color(lit, rise * (1 - v)))
	if not _on or drift:
		var top := floor_y - (330 if style == "keys" else 245) + 10 * sin(_age * 8)
		draw_colored_polygon(PackedVector2Array([Vector2(s - 38, top - 6), Vector2(s + 38, top - 6), Vector2(s, top + 46)]), Fx.LINE)
		draw_colored_polygon(PackedVector2Array([Vector2(s - 26, top), Vector2(s + 26, top), Vector2(s, top + 34)]), Color("b8ffd0"))


func _eye(at: Vector2, r: float, open: float, iris: Color) -> void:
	if r < 2:
		return
	var rim: PackedVector2Array = []
	var ball: PackedVector2Array = []
	for i in 20:
		var a := TAU * i / 20
		var v := Vector2(cos(a), sin(a) * open * (0.72 + 0.1 * absf(cos(a))))
		rim.append(at + v * (r + 5) + Vector2(0, signf(sin(a)) * 2))
		ball.append(at + v * r)
	draw_colored_polygon(rim, Fx.LINE)
	if open < 0.12:
		return
	draw_colored_polygon(ball, Color("fff8ec"))
	var look := (Game.main.player.center() - at).limit_length(r * 0.34) * Vector2(1, open)
	draw_circle(at + look, r * 0.5 * minf(open * 1.3, 1), iris)
	draw_circle(at + look, r * 0.24 * minf(open * 1.3, 1), Fx.LINE)
	draw_circle(at + look + Vector2(-r * 0.16, -r * 0.18), r * 0.1, Color.WHITE)


## 끝이 뾰족한 거대한 열쇠. tip은 아래쪽 끝, high는 길이
func _key(tip: Vector2, high: float, tint: Color, a: float, big := 1.0) -> void:
	var pale := tint.lerp(Color.WHITE, 0.55)
	var ring := tip + Vector2(0, -high)
	for layer: Array in [[7.0, Color(Fx.LINE, a)], [0.0, Color(tint, a)]]:
		var o: float = layer[0]
		draw_line(ring + Vector2(0, 20 * big), tip + Vector2(0, -34 * big), layer[1], 15 * big + o * 1.6)
		draw_colored_polygon(PackedVector2Array([tip + Vector2(-17 * big - o, -40 * big), tip + Vector2(0, -52 * big - o), tip + Vector2(17 * big + o, -40 * big), tip + Vector2(0, o * 1.2)]), layer[1])
		for i in 2: # 열쇠 이
			draw_rect(Rect2(tip + Vector2(4 * big - o * 0.6, (-104 - i * 34) * big - o * 0.6), Vector2((34 - i * 9) * big + o * 1.2, 19 * big + o * 1.2)), layer[1])
		draw_arc(ring, 25 * big, 0, TAU, 28, layer[1], 14 * big + o * 1.7)
	draw_line(ring + Vector2(-3 * big, 34 * big), tip + Vector2(-3 * big, -46 * big), Color(pale, a), 4 * big)
	draw_arc(ring, 27 * big, PI * 1.05, PI * 1.6, 10, Color(pale, a), 4 * big)


func _draw_keys(u: float) -> void:
	var past := _age - wait
	var edge: Array = _spans()
	for span: Array in edge:
		var n := maxi(1, int((span[1] - span[0]) / 84.0))
		for i in n:
			var x: float = span[0] + (i + 0.5) * (span[1] - span[0]) / n
			var odd := fposmod(sin(x * 12.9898) * 43758.5, 1.0) # 자리마다 정해진 어긋남
			var came := clampf((_age - odd * wait * 0.35) / 0.22, 0, 1)
			if came <= 0.0:
				continue
			var hang := floor_y - 385 - odd * 110
			var a := came
			var y := hang - 60 * (1 - ease(came, 0.3))
			if not _on: # 매달려 점점 세게 떨다가, 떨어지기 직전에 한 번 치켜든다
				y += sin(_age * 50 + x) * 5 * u * u - 80 * smoothstep(0.86, 1.0, u)
			else:
				var down := clampf(past / (0.07 + 0.05 * odd), 0, 1)
				y = lerpf(hang - 80, floor_y + 16, down * down)
				a = _fade()
				if past < 0.16: # 떨어진 자국
					draw_polygon(PackedVector2Array([Vector2(x - 15, y - 230), Vector2(x + 15, y - 230), Vector2(x + 6, hang - 330), Vector2(x - 6, hang - 330)]), PackedColorArray([Color(1, 1, 1, 0.8), Color(1, 1, 1, 0.8), Color(color, 0), Color(color, 0)]))
				if down >= 1.0: # 박힌 자리의 금과 불꽃
					var flash := 1.0 - clampf(past / 0.3, 0, 1)
					draw_colored_polygon(PackedVector2Array([Vector2(x - 40, floor_y), Vector2(x - 24, floor_y - 34 * flash - 6), Vector2(x - 8, floor_y - 8), Vector2(x + 10, floor_y - 44 * flash - 6), Vector2(x + 22, floor_y - 9), Vector2(x + 42, floor_y)]), Color(color.lerp(Color.WHITE, 0.5), 0.9 * a))
			_key(Vector2(x, y), 215 + 40 * odd, color.lerp(GOLD, 0.0 if int(i) % 3 else 0.9), a, 1.0)


## 성문이 통째로 내려온다. 문짝은 안전한 틈에 맞물려 함께 움직인다
func _draw_gate(u: float) -> void:
	var past := _age - wait
	var step := floorf(u * 5.0) + ease(clampf(fposmod(u * 5.0, 1.0) * 3.0, 0, 1), 0.3) # 철컥철컥 내려온다
	var low := lerpf(floor_y - 850, floor_y - 430, minf(step / 5.0, 1.0))
	if _on:
		low = lerpf(floor_y - 430, floor_y + 6, pow(clampf(past / 0.09, 0, 1), 2))
		if past > live: # 다시 걷어 올린다
			low -= 900 * pow(1 - _fade(), 2)
	var shake := Vector2(0, 0 if not _on or past > 0.35 else 7 * sin(_age * 90) * (1 - past / 0.35))
	for span: Array in _spans():
		if span[1] - span[0] < 10:
			continue
		var inner_left := absf(span[1] - _nearest(span[1])) < wide # 틈이 오른쪽에 있는 문짝
		_leaf(span[0], span[1], low + shake.y, inner_left)
	if _on and past < 0.4: # 바닥을 찍은 불꽃
		var f := 1 - past / 0.4
		for span: Array in _spans():
			var x: float = span[0]
			while x < span[1]:
				draw_colored_polygon(PackedVector2Array([Vector2(x, floor_y), Vector2(x + 14, floor_y - (30 + 60 * absf(sin(x))) * f), Vector2(x + 30, floor_y)]), Color(1, 0.85, 0.45, f))
				x += 38


func _leaf(x0: float, x1: float, low: float, hinge_right: bool) -> void:
	var top := TOP
	if low - top < 40:
		return
	var a := _fade() * 0.5 + 0.5
	draw_rect(Rect2(x0, top, x1 - x0, low - top), Color(Fx.LINE, a))
	var from := x1 if hinge_right else x0
	var d := -1.0 if hinge_right else 1.0
	var plank := 92.0
	var i := 0
	while i * plank < x1 - x0: # 널빤지
		var a0 := from + d * (i * plank + 5)
		var a1 := from + d * minf((i + 1) * plank - 5, x1 - x0)
		if absf(a1 - a0) > 4 and (a1 - a0) * d > 0:
			var r := Rect2(minf(a0, a1), top, absf(a1 - a0), low - top - 8)
			draw_rect(r, Color(IRON.lerp(IRON_LIT, 0.35 * float(i % 2)), a))
			draw_rect(Rect2(r.position, Vector2(7, r.size.y)), Color(IRON_LIT, a))
			var mid := r.get_center().x
			draw_colored_polygon(PackedVector2Array([Vector2(mid - 30, low - 10), Vector2(mid + 30, low - 10), Vector2(mid, low + 38 * float(not _on))]), Color(Fx.LINE, a)) # 아래로 난 쇠못. 땅에 박히면 보이지 않는다
			if not _on:
				draw_colored_polygon(PackedVector2Array([Vector2(mid - 21, low - 8), Vector2(mid + 21, low - 8), Vector2(mid, low + 25)]), Color("aab6e6"))
		i += 1
	for y: float in [low - 120, low - 420, low - 720]: # 금띠와 못
		if y < top:
			continue
		draw_rect(Rect2(x0, y - 23, x1 - x0, 46), Color(Fx.LINE, a))
		draw_rect(Rect2(x0, y - 17, x1 - x0, 34), Color(GOLD_DARK, a))
		draw_rect(Rect2(x0, y - 17, x1 - x0, 11), Color(GOLD, a))
		var n := 0
		while n * plank + 46 < x1 - x0:
			var at := Vector2(from + d * (n * plank + 46), y)
			draw_circle(at, 10, Color(Fx.LINE, a))
			draw_circle(at + Vector2(0, -1), 6.5, Color("fff0b0"))
			n += 1
	var e := 0
	while e * 552 + 276 < x1 - x0: # 문에 박힌 눈. 니유를 쫓는다
		_eye(Vector2(from + d * (e * 552 + 230), low - 270), 62, 1.0 if _on else 0.35 + 0.25 * sin(_age * 3 + e), Color("5fe0ff") if not _on else Color("ff4a5a"))
		e += 1
	draw_rect(Rect2(from - (26 if hinge_right else 0), top, 26, low - top), Color(Fx.LINE, a)) # 틈 쪽 모서리
	draw_rect(Rect2(from - (20 if hinge_right else -6), top, 14, low - top), Color(GOLD, a))
	if _on and drift and absf(sin(_age * 21)) > 0.4: # 바닥을 긁으며 불꽃이 튄다
		for j in 4:
			draw_line(Vector2(from, floor_y - 4), Vector2(from, floor_y - 4) + Vector2(-signf(drift) * randf_range(20, 90), -randf_range(5, 60)), Color(1, 0.8, 0.4, 0.9), 4)


## 어둠: 짙은 어둠 속에서 수많은 눈이 뜬다
func _draw_dark(u: float) -> void:
	var deep := (0.55 * u if not _on else 0.93) * _fade()
	for span: Array in _spans():
		var soft := minf(70.0, (span[1] - span[0]) / 2)
		var c := Color(0.05, 0.0, 0.09, deep)
		var l: float = span[0] + (soft if span[0] > 1 else 0.0)
		var r: float = span[1] - (soft if span[1] < Game.main.room.width() - 1 else 0.0)
		draw_rect(Rect2(l, TOP, r - l, floor_y - TOP), c)
		if span[0] > 1:
			draw_polygon(PackedVector2Array([Vector2(span[0], TOP), Vector2(l, TOP), Vector2(l, floor_y), Vector2(span[0], floor_y)]), PackedColorArray([Color(c, 0), c, c, Color(c, 0)]))
		if span[1] < Game.main.room.width() - 1:
			draw_polygon(PackedVector2Array([Vector2(r, TOP), Vector2(span[1], TOP), Vector2(span[1], floor_y), Vector2(r, floor_y)]), PackedColorArray([c, Color(c, 0), Color(c, 0), c]))
	var x := 60.0
	var i := 0
	while x < Game.main.room.width():
		for row in 3:
			var odd := fposmod(sin(x * 7.13 + row * 91.7) * 43758.5, 1.0)
			var at := Vector2(x + odd * 90, floor_y - 150 - row * 215 - odd * 90)
			if absf(at.x - _nearest(at.x)) < wide / 2 + 50:
				continue
			var open := clampf((_age - wait * (0.25 + 0.6 * odd)) / 0.25, 0, 1) if not _on else 1.0
			if _on and fposmod(_age * 0.8 + odd * 7, 1.0) > 0.93:
				open = 0.1
			_eye(at, (20 + 26 * odd) * clampf(_age * 3, 0, 1) * _fade(), maxf(open, 0.08), Color("ff2a4a"))
		x += 185
		i += 1


## 불길: 바닥에서 불꽃이 치솟는다. 불덩이는 rain이 쏟는다
func _draw_fire() -> void:
	if not _on:
		return
	var up := clampf((_age - wait) / 0.1, 0, 1) * _fade()
	for layer: Array in [[1.0, Color("a81c2c")], [0.78, Color("ff6a2a")], [0.5, Color("ffc83a")], [0.26, Color("fff3c0")]]:
		for span: Array in _spans():
			var x: float = span[0]
			while x < span[1] - 10:
				var odd := fposmod(sin(x * 3.7) * 43758.5, 1.0)
				var h: float = (120 + 130 * odd) * (0.75 + 0.25 * sin(_age * 26 + x)) * up * layer[0]
				var w := minf(62.0, span[1] - x)
				var lean := 16 * sin(_age * 17 + x * 0.7)
				if h > 5:
					draw_colored_polygon(PackedVector2Array([Vector2(x - 8, floor_y), Vector2(x + w * 0.16, floor_y - h * 0.45), Vector2(x + w * 0.5 + lean, floor_y - h), Vector2(x + w * 0.8, floor_y - h * 0.4), Vector2(x + w + 8, floor_y)]), layer[1])
				x += 46
