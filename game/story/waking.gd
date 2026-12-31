class_name Waking
extends Control
## 시뮬레이션이 끝난 뒤, 유리관 속의 니유가 눈을 뜬다. 물이 빠지고 유리가 올라간다. Esc로 건너뛴다

signal finished

const OL := Color("241433")
const HALF := 330.0 ## 유리관 안쪽 너비의 절반

var _t := 0.0
var _over := false
var _awake := false
var _heard := {}
var _sleep: Texture2D = load("res://story/art/sleep.png")
var _wake: Texture2D = load("res://story/art/wake.png")


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func skip() -> void:
	if not _over:
		_over = true
		finished.emit()


func _once(what: String, at: float, volume := -4.0) -> void:
	if _t >= at and not _heard.has(what):
		_heard[what] = true
		Game.sfx(what, volume, 0.0)


func _process(delta: float) -> void:
	_t += delta
	_awake = _t > 1.75 and _t < 1.87 or _t > 2.25 and _t < 2.95 or _t > 3.07 # 눈을 깜박이다가 뜬다
	_once("drain", 3.3)
	_once("latch", 4.75)
	_once("shutter", 4.9, -7.0)
	if _t > 6.1:
		skip()
	queue_redraw()


func _draw() -> void:
	var c := size / 2
	var dry := smoothstep(3.3, 4.7, _t)
	var lift := smoothstep(4.9, 5.7, _t)
	draw_rect(Rect2(Vector2.ZERO, size), Color("1a1730"))
	for i in 7: # 어두운 방의 흐린 불빛
		var at := Vector2(fposmod(i * 397.0 + 130, size.x), 160 + fposmod(i * 263.0, 620))
		for k in 5:
			draw_circle(at, 26 + k * 20, Color(Color("6fe6ff") if i % 2 else Color("ff8a5a"), 0.022))
	# 관 안쪽
	var top := 118.0
	var low := size.y - 96
	draw_rect(Rect2(c.x - HALF, top, HALF * 2, low - top), Color("173a56"))
	for k in 6:
		draw_circle(Vector2(c.x, c.y - 30), 330 - k * 46, Color(0.45, 0.95, 1.0, 0.035))
	# 니유
	var bob := sin(_t * 1.6) * 11 * (1 - dry)
	var tex := _wake if _awake else _sleep
	var tall := 800.0
	var wide := tall * tex.get_width() / tex.get_height()
	draw_texture_rect(tex, Rect2(c.x - wide / 2, low - 14 - tall - 18 * (1 - dry) + bob, wide, tall), false, Color(0.68, 0.92, 1.0).lerp(Color.WHITE, dry))
	# 물과 거품
	var level := lerpf(top - 20, low, dry)
	if dry < 1.0:
		var water := PackedVector2Array([Vector2(c.x + HALF, low), Vector2(c.x - HALF, low)])
		for i in 23:
			water.append(Vector2(c.x - HALF + HALF * 2 * i / 22.0, minf(low - 1, level + 7 * sin(i * 0.9 + _t * 6))))
		draw_colored_polygon(water, Color(0.32, 0.82, 0.95, 0.24))
		for i in 26:
			var u := fposmod(_t * (0.16 + 0.03 * (i % 4)) * (1 + 1.5 * dry) + i * 0.173, 1.0)
			var at := Vector2(c.x + (fposmod(i * 0.618, 1.0) * 2 - 1) * (HALF - 24) + 9 * sin(_t * 2 + i), low - u * (low - top))
			if at.y > level + 14:
				draw_arc(at, 5 + i % 5 * 2.4, 0, TAU, 18, Color(0.85, 1, 1, 0.65), 2.5, true)
	# 유리: 위로 올라간다
	var up := -lift * (low - top)
	if lift < 1.0:
		draw_rect(Rect2(c.x - HALF, top, HALF * 2, low - top + up), Color(0.7, 0.95, 1.0, 0.07))
		for s: Array in [[-0.80, 0.16], [-0.56, 0.05], [0.72, 0.07]]:
			var x: float = c.x + HALF * s[0]
			var w: float = HALF * s[1]
			var y1 := low - 60 + up
			if y1 > top + 60:
				draw_colored_polygon(PackedVector2Array([Vector2(x + 30, top + 40), Vector2(x + 30 + w, top + 40), Vector2(x + w, y1), Vector2(x, y1)]), Color(1, 1, 1, 0.16))
		draw_rect(Rect2(c.x - HALF, low - 12 + up, HALF * 2, 12), Color("c8f4ff", 0.75))
	# 쇠 테두리
	for d: float in [-1.0, 1.0]:
		var x: float = c.x + d * (HALF + 34)
		draw_rect(Rect2(x - 40, 60, 80, size.y), OL)
		draw_rect(Rect2(x - 32, 60, 64, size.y), Color("5a5488"))
		draw_rect(Rect2(x - 24, 60, 12, size.y), Color("8a84bc"))
		for i in 5:
			draw_circle(Vector2(x + 12, 210 + i * 170), 11, OL)
			draw_circle(Vector2(x + 12, 210 + i * 170), 6, Color("b9b4de"))
	for r: Array in [[Rect2(c.x - 450, -20, 900, 146), "5a5488"], [Rect2(c.x - 470, low - 6, 940, 130), "4a4474"]]:
		draw_rect((r[0] as Rect2).grow(8), OL)
		draw_rect(r[0], Color(r[1]))
	draw_rect(Rect2(c.x - 442, 100, 884, 10), Color("8a84bc"))
	draw_rect(Rect2(c.x - 462, low + 2, 924, 9), Color("8a84bc"))
	var panel := Rect2(c.x - 230, 14, 460, 74)
	draw_rect(panel.grow(6), OL)
	draw_rect(panel, Color("0e2030"))
	var word := "기억 이전 중" + ".".repeat(int(_t * 3) % 4) if _t < 2.25 else "기억 이전 완료"
	draw_string(Game.font, Vector2(c.x - Game.font.get_string_size("기억 이전 완료", HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x / 2, 66), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color("63f0ff") if _t < 2.25 else Color("7dffb0"))
	for i in 5:
		var on := _t < 2.25 and int(_t * 5) % 5 == i or _t >= 2.25
		draw_circle(Vector2(c.x - 200 + i * 100, low + 52), 19, OL)
		draw_circle(Vector2(c.x - 200 + i * 100, low + 52), 13, (Color("7dffb0") if _t >= 2.25 else Color("63f0ff")) if on else Color("2a3a58"))
	# 유리가 올라갈 때 새어 나오는 김
	if _t > 4.8:
		for i in 44:
			var age := _t - 4.8 - (i % 11) * 0.05
			if age > 0.0:
				var side := -1.0 if i % 2 else 1.0
				var at := Vector2(c.x + side * (HALF * fposmod(i * 0.37, 1.0) + age * 260 * fposmod(i * 0.71, 1.0)), low - 10 - age * 120 * fposmod(i * 0.53, 1.0))
				draw_circle(at, 34 + age * 95, Color(0.93, 0.98, 1.0, 0.17 * clampf(1.5 - age, 0, 1)))
