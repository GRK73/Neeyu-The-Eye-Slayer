class_name Danger
extends Node2D
## 군단장과 보스가 미리 보여 주는 공격 자리. wait초 동안 붉게 차오르다가 live초 동안 아프다.
## from에서 to까지 wide 굵기의 곧은 자리다. 기둥은 바닥에서 위로, 바닥 전체는 왼쪽에서 오른쪽으로 긋는다.

var from := Vector2.ZERO
var to := Vector2.ZERO
var wide := 60.0
var wait := 0.6
var live := 0.2
var damage := 12.0
var by: Mob
var style := "light" ## light 빛줄기 · spike 솟는 가시 · ice 얼음 · rock 바위 · bars 쇠창살 · floor 땅 울림 · slash 칼자국 · arrow 화살 · latch 벽에서 튀어나오는 빗장
var color := Color("ff4a5a")
var sound := ""
var silent := false ## 처음에 울리는 예고 소리를 내지 않는다
var _age := 0.0
var _hit := false
var _on := false
static var _arrow: Texture2D = load("res://mobs/art/shot_arrow.png")


static func line(a: Vector2, b: Vector2, set_up := {}) -> Danger:
	var d := Danger.new()
	d.from = a
	d.to = b
	for key: String in set_up:
		d.set(key, set_up[key])
	Game.main.room.add_child(d)
	return d


## 바닥 x자리에서 솟거나 내리꽂히는 기둥
static func column(x: float, floor_y: float, height: float, set_up := {}) -> Danger:
	return line(Vector2(x, floor_y), Vector2(x, floor_y - height), set_up)


## 방바닥 전체. 뛰어오르거나 발판 위에 있으면 맞지 않는다
static func ground(floor_y: float, set_up := {}) -> Danger:
	return line(Vector2(130, floor_y - 21), Vector2(Game.main.room.width() - 130, floor_y - 21), {wide = 42.0, style = "floor"}.merged(set_up, true))


static func clear() -> void:
	for d: Node in Game.get_tree().get_nodes_in_group("dangers"):
		d.queue_free()


func _ready() -> void:
	add_to_group("dangers")
	if by is Boss: # 느린 공격이면 경고도 그만큼 길다
		wait /= (by as Boss).pace()
	z_index = 4
	if not silent:
		Game.sfx("warn", -13.0, 0.03)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= wait and not _on:
		_on = true
		if sound:
			Game.sfx(sound, -5.0)
		if style == "burst":
			Game.main.fx.boom((from + to) / 2)
			Game.shake(0.5)
	if _on and not _hit and _age < wait + live and touches(Game.main.player.hurt_rect().grow(-3)):
		var who: Mob = by if is_instance_valid(by) and by.can_be_hit() else null
		_hit = Game.main.player.hurt(damage, who.position.x if who else (from.x + to.x) / 2, who)
	if _age > wait + live + 0.16:
		queue_free()
	queue_redraw()


func touches(r: Rect2) -> bool:
	r = r.grow(wide / 2) if absf(from.x - to.x) > 1 and absf(from.y - to.y) > 1 else r.grow_individual(wide / 2, 0, wide / 2, 0) if absf(from.x - to.x) <= 1 else r.grow_individual(0, wide / 2, 0, wide / 2)
	if r.has_point(from) or r.has_point(to):
		return true
	var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		if Geometry2D.segment_intersects_segment(from, to, c[i], c[(i + 1) % 4]) != null:
			return true
	return false


func _quad(width: float, tint: Color) -> void:
	var n := (to - from).normalized().orthogonal() * width / 2
	draw_colored_polygon(PackedVector2Array([from + n, to + n, to - n, from - n]), tint)


func _draw() -> void:
	var way := to - from
	var n := way.normalized().orthogonal()
	if not _on:
		var u := _age / wait
		var k := 0.6 + 0.4 * sin(_age * 26)
		_quad(wide, Color(1, 0.2, 0.28, 0.13 + 0.07 * k))
		_quad(maxf(wide * u, 1.0), Color(1, 0.25, 0.3, 0.2)) # 다 차오르면 온다
		for s: float in [-1, 1]:
			draw_line(from + n * wide / 2 * s, to + n * wide / 2 * s, Color(1, 0.35, 0.4, 0.45 + 0.4 * k), 3.0)
		if style == "latch":
			_draw_latch(0.03 + 0.02 * sin(_age * 60) * u, 1.0)
		elif style == "bars": # 떨어질 창살의 끝이 위에서 떨며 기다린다
			_draw_bars(to.y + 90 + 60 * u + 4 * sin(_age * 55) * u, minf(_age * 6, 1))
		return
	var past := _age - wait
	var grow := clampf(past / 0.06, 0, 1)
	var fade := 1.0 - clampf((past - live) / 0.16, 0, 1)
	match style:
		"light":
			for layer: Array in [[1.25, Color(color, 0.3)], [1.0, Color("3b0014")], [0.84, color], [0.55, color.lerp(Color.WHITE, 0.7)], [0.26, Color.WHITE]]:
				_quad(maxf(wide * layer[0] * grow * fade, 0.5), layer[1])
		"spike", "ice", "rock":
			var tint: Array = {spike = [Color("6a3a9a"), Color("c79bff")], ice = [Color("5fc8f0"), Color("eafcff")], rock = [Color("8a5a3a"), Color("ffcf8a")]}[style]
			var tall := way.length() * grow * fade
			for i: float in [-1, 1, 0]:
				var h := tall * (1.0 if i == 0 else 0.66)
				var x := from.x + i * wide * 0.28
				var w := wide * (0.3 if i == 0 else 0.24)
				var tip := Vector2(x + i * wide * 0.12, from.y - h)
				draw_colored_polygon(PackedVector2Array([Vector2(x - w - 5, from.y), tip + Vector2(0, -12), Vector2(x + w + 5, from.y)]), Fx.LINE)
				if h > 12:
					draw_colored_polygon(PackedVector2Array([Vector2(x - w, from.y), tip, Vector2(x + w, from.y)]), tint[0])
					draw_colored_polygon(PackedVector2Array([Vector2(x - w * 0.6, from.y), tip, Vector2(x - w * 0.05, from.y)]), tint[1])
		"bars":
			_draw_bars(lerpf(to.y + 150, from.y + 8, grow * grow), fade)
			if past < 0.25: # 땅에 박히며 튀는 불꽃
				var f := 1.0 - past / 0.25
				for i in 5:
					var x := from.x + (i - 2) * wide * 0.24
					draw_colored_polygon(PackedVector2Array([Vector2(x - 9, from.y), Vector2(x + (i - 2) * 9, from.y - (30 + 22 * (i % 2)) * f - 4), Vector2(x + 9, from.y)]), Color(1, 0.88, 0.5, f))
		"latch":
			_draw_latch(clampf(past / 0.07, 0, 1), fade)
		"floor":
			var y := from.y + wide / 2
			for i in int(way.length() / 46):
				var h := (34 + 30 * absf(sin(i * 2.7))) * grow * fade
				var x := from.x + i * 46 + 23
				if h > 3:
					draw_colored_polygon(PackedVector2Array([Vector2(x - 26, y), Vector2(x + 4, y - h - 9), Vector2(x + 28, y)]), Fx.LINE)
					draw_colored_polygon(PackedVector2Array([Vector2(x - 19, y), Vector2(x + 4, y - h), Vector2(x + 21, y)]), Color("ffd27a"))
		"slash":
			var mid := (from + to) / 2
			for layer: Array in [[0.62, Fx.LINE], [0.46, color], [0.24, Color.WHITE]]:
				var w: float = wide * layer[0] * fade / 2
				if w > 0.5:
					draw_colored_polygon(PackedVector2Array([from, mid + n * w, to, mid - n * w]), layer[1])
		"arrow":
			_quad(wide * 0.5 * fade, Color(1, 0.95, 0.7, 0.4))
			draw_set_transform(from.lerp(to, clampf(past / live, 0, 1)), way.angle())
			draw_texture(_arrow, -_arrow.get_size() / 2, Color(1, 1, 1, fade))
			draw_set_transform(Vector2.ZERO)


## 쇠창살 한 칸. low는 뾰족한 끝의 높이
func _draw_bars(low: float, a: float) -> void:
	var top := to.y - 700
	var line := Color(Fx.LINE, a)
	for i in 3:
		var x := from.x + (i - 1) * wide * 0.34
		draw_line(Vector2(x, top), Vector2(x, low - 26), line, 25)
		draw_line(Vector2(x, top), Vector2(x, low - 28), Color(Color("5a6aa8"), a), 15)
		draw_line(Vector2(x - 4, top), Vector2(x - 4, low - 30), Color(Color("b4c4f4"), a), 4)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 19, low - 44), Vector2(x, low - 58), Vector2(x + 19, low - 44), Vector2(x, low + 6)]), line)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 12, low - 42), Vector2(x, low - 50), Vector2(x + 12, low - 42), Vector2(x, low - 8)]), Color(Color("ffcf3f"), a))
	for y: float in [low - 120, low - 340, low - 560]:
		draw_rect(Rect2(from.x - wide / 2 - 4, y - 16, wide + 8, 32), line)
		draw_rect(Rect2(from.x - wide / 2 + 1, y - 10, wide - 2, 20), Color(Color("b07a1c"), a))
		draw_rect(Rect2(from.x - wide / 2 + 1, y - 10, wide - 2, 7), Color(Color("ffcf3f"), a))
		draw_circle(Vector2(from.x, y), 13, line)
		draw_circle(Vector2(from.x, y), 9, Color(Color("fff8ec"), a))
		draw_circle(Vector2(from.x, y), 4.5, Color(Color("ff4a5a"), a))


## 쇠빗장. 양쪽 벽의 고리에서 튀어나와 가운데에서 맞물린다. out은 나온 정도(0~1)
func _draw_latch(out: float, a: float) -> void:
	var line := Color(Fx.LINE, a)
	var h := wide * 0.42
	var mid := (from.x + to.x) / 2
	for d: float in [-1, 1]:
		var root := from.x if d > 0 else to.x
		var tip := lerpf(root, mid, out)
		if absf(tip - root) > 40:
			draw_rect(Rect2(minf(root, tip), from.y - h - 6, absf(tip - root), h * 2 + 12), line)
			draw_rect(Rect2(minf(root, tip), from.y - h, absf(tip - root), h * 2), Color(Color("5a6aa8"), a))
			draw_rect(Rect2(minf(root, tip), from.y - h, absf(tip - root), h * 0.5), Color(Color("c6d2fa"), a))
			draw_rect(Rect2(minf(root, tip), from.y + h * 0.55, absf(tip - root), h * 0.45), Color(Color("39447a"), a))
			var x := root + d * 90
			while (tip - x) * d > 30: # 금테와 눈
				draw_rect(Rect2(x - 17, from.y - h - 6, 34, h * 2 + 12), line)
				draw_rect(Rect2(x - 11, from.y - h - 2, 22, h * 2 + 4), Color(Color("ffcf3f"), a))
				x += d * 190
			draw_colored_polygon(PackedVector2Array([Vector2(tip - d * 6, from.y - h - 10), Vector2(tip + d * 34, from.y), Vector2(tip - d * 6, from.y + h + 10), Vector2(tip - d * 44, from.y + h + 10), Vector2(tip - d * 44, from.y - h - 10)]), line)
			draw_colored_polygon(PackedVector2Array([Vector2(tip - d * 9, from.y - h - 3), Vector2(tip + d * 22, from.y), Vector2(tip - d * 9, from.y + h + 3), Vector2(tip - d * 37, from.y + h + 3), Vector2(tip - d * 37, from.y - h - 3)]), Color(Color("ffcf3f"), a))
		draw_rect(Rect2(root - 34, from.y - h - 26, 68, h * 2 + 52), line) # 벽의 고리
		draw_rect(Rect2(root - 26, from.y - h - 18, 52, h * 2 + 36), Color(Color("b07a1c"), a))
		draw_rect(Rect2(root - 26, from.y - h - 18, 52, 11), Color(Color("ffcf3f"), a))
		draw_rect(Rect2(root - 14, from.y - h, 28, h * 2), line)
	if out >= 1.0: # 맞물리는 순간
		var f := 1.0 - clampf((_age - wait - 0.07) / 0.2, 0, 1)
		for i in 10:
			var v := Vector2.from_angle(TAU * i / 10 + 0.2)
			draw_line(Vector2(mid, from.y) + v * 30, Vector2(mid, from.y) + v * (60 + 70 * f), Color(1, 0.9, 0.55, f), 9 * f + 0.5)
