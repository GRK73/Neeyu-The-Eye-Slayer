class_name Portal
extends Node2D
## 문지기가 여는 문. 땅에서 솟아 양쪽으로 열리고, 안에서 소용돌이가 돈다. 드나든 뒤에는 쾅 닫히며 사라진다.

var color := Color("5fe0ff")
var life := 0.9
var hold := 0.0 ## 이만큼 닫힌 채로 서 있다가 열린다
var _age := 0.0


static func open(at: Vector2, tint: Color, stay := 0.9, shut := 0.0) -> Portal:
	var p := Portal.new()
	p.position = at
	p.color = tint
	p.life = stay
	p.hold = shut
	Game.main.room.add_child(p)
	return p


func _ready() -> void:
	z_index = 1 # 보스(2)의 뒤
	Game.sfx("latch", -4.0, 0.05)


func _physics_process(delta: float) -> void:
	var before := _age
	_age += delta
	if before < life and _age >= life:
		Game.sfx("clang", -10.0, 0.05, 0.7)
		Game.main.fx.burst(position + Vector2(0, -110), color, 10)
	if _age > life + 0.18:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var rise := ease(clampf(_age / 0.12, 0, 1), 0.3)
	var gone := clampf((_age - life) / 0.18, 0, 1)
	var wide := 82.0 * (1.0 - gone)
	var high := 250.0 * rise
	if wide < 4 or high < 10:
		return
	var shape := func(w: float, h: float) -> PackedVector2Array:
		var out: PackedVector2Array = [Vector2(-w, 0)]
		for i in 11:
			var a := PI + PI * i / 10.0
			out.append(Vector2(cos(a) * w, -h * 0.66 + sin(a) * h * 0.34))
		out.append(Vector2(w, 0))
		return out
	draw_colored_polygon(shape.call(wide + 26, high + 26), Fx.LINE)
	draw_colored_polygon(shape.call(wide + 19, high + 19), Color("6d78b4"))
	draw_colored_polygon(shape.call(wide + 7, high + 7), Color("ffcf3f"))
	draw_colored_polygon(shape.call(wide, high), Color("120a26"))
	for i in 5: # 소용돌이
		var r := wide * (0.92 - i * 0.17)
		draw_set_transform(Vector2(0, -high * 0.45), 0, Vector2(1, 1.35))
		draw_arc(Vector2.ZERO, r, _age * (9 + i * 2) + i, _age * (9 + i * 2) + i + PI * 1.3, 22, Color(color.lerp(Color.WHITE, 0.16 * i), 0.85), 9)
	draw_set_transform(Vector2.ZERO)
	var ajar := ease(clampf((_age - hold - 0.06) / 0.14, 0, 1), 0.4) * (1.0 - smoothstep(life - 0.14, life, _age))
	for d: float in [-1, 1]: # 문짝
		var x := d * wide
		var inner := lerpf(0.0, x * 0.82, ajar)
		var top := -high * 0.8
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(inner, 14 * ajar), Vector2(inner, top - 26 * ajar), Vector2(x, top)]), Fx.LINE)
		var pad := signf(inner - x) * 6.0
		if absf(x - inner) > 16:
			draw_colored_polygon(PackedVector2Array([Vector2(x + pad, -6), Vector2(inner - pad, 6 * ajar), Vector2(inner - pad, top - 20 * ajar + 7), Vector2(x + pad, top + 7)]), Color("46538a"))
			for y: float in [0.25, 0.68]:
				draw_line(Vector2(x + pad, top * y), Vector2(inner - pad, top * y), Color("ffcf3f"), 10)
	var c := Vector2(0, -high - 14)
	draw_circle(c, 27, Fx.LINE)
	draw_circle(c, 20, Color("fff8ec"))
	draw_circle(c + Vector2(4 * sin(_age * 6), 0), 11, color)
	draw_circle(c + Vector2(4 * sin(_age * 6), 0), 5, Fx.LINE)
