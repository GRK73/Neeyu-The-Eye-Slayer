class_name Background
extends Node2D
## 겹겹이 다른 빠르기로 움직이는 밤 숲. 달은 눈이라서 니유를 눈으로 좇고 가끔 깜박인다.

const LAYERS := [["hills", 0.12, 40.0], ["trees_far", 0.26, -10.0], ["trees_near", 0.5, 30.0]] ## [그림, 카메라를 따라 움직이는 정도, 바닥에서 띄우는 높이]
var _tex := {}
var _t := 0.0
var _iris := Vector2.ZERO
var _feet := 0.0


func _ready() -> void:
	for n in ["sky", "stars", "moon", "moon_iris", "moon_lid", "hills", "trees_far", "trees_near"]:
		_tex[n] = load("res://world/art/%s.png" % n)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	var main := Game.main
	if main.room == null:
		return
	var cam := main.view_center()
	var low := main.room.bottom() * Main.ZOOM - (cam.y * Main.ZOOM + size.y / 2) # 화면 아래로 남은 길이
	modulate = main.room.mood
	if main.room.theme != "forest":
		call("_" + main.room.theme, size, cam)
		return
	draw_texture_rect(_tex.sky, Rect2(Vector2.ZERO, size), false)
	draw_texture(_tex.stars, Vector2(-cam.x * 0.01, 0))
	var moon := Vector2(size.x * 0.68 - cam.x * 0.03, 250 + low * 0.04)
	draw_texture(_tex.moon, moon - Vector2(280, 280))
	var look := (main.player.center() - cam) * Main.ZOOM + size / 2 - moon
	_iris = _iris.lerp(look.limit_length(900) / 900 * Vector2(62, 54), 0.06)
	var angry := main.room.name == "Boss1"
	draw_texture(_tex.moon_iris, moon + _iris - Vector2(120, 120), Color(1.0, 0.45, 0.4) if angry else Color.WHITE)
	var blink := fmod(_t, 6.5)
	if blink < 0.16:
		draw_texture(_tex.moon_lid, moon - Vector2(180, 180))
	for l: Array in LAYERS:
		var tex: Texture2D = _tex[l[0]]
		var x := fposmod(-cam.x * l[1], 1920.0) - 1920.0
		var y: float = size.y - tex.get_height() + low * l[1] - l[2]
		while x < size.x:
			draw_texture(tex, Vector2(x, y))
			x += 1920.0
		draw_rect(Rect2(0, y + tex.get_height() - 1, size.x, 400), {hills = Color("34587c"), trees_far = Color("2a4a6c"), trees_near = Color("1c3050")}[l[0]])
		if l[0] != "trees_near": # 멀수록 안개가 낀다
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.42, 0.66, 0.72, 0.07))


## 동굴: 겹겹의 바위 그늘과 어둠 속에서 깜박이는 눈들
func _cave(size: Vector2, cam: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("2c2450"))
	for k in 3:
		var pace: float = [0.12, 0.26, 0.45][k]
		var color: Color = [Color("382d62"), Color("2f2557"), Color("231a45")][k]
		var step: float = [420.0, 360.0, 460.0][k]
		var from := int(cam.x * pace / step) - 1
		for i in range(from, from + int(size.x / step) + 4):
			var r := fposmod(sin(i * 12.9898 + k * 78.2) * 43758.5, 1.0)
			var x := i * step - cam.x * pace + r * 160
			var w := 120.0 + 110 * r
			var h := size.y * (0.22 + 0.24 * r - 0.03 * k)
			draw_colored_polygon(PackedVector2Array([Vector2(x - w, -5), Vector2(x + w, -5), Vector2(x + w * 0.35, h * 0.6), Vector2(x + 10, h), Vector2(x - w * 0.4, h * 0.55)]), color)
			draw_colored_polygon(PackedVector2Array([Vector2(x + 200 - w, size.y + 5), Vector2(x + 200 + w, size.y + 5), Vector2(x + 200 + w * 0.3, size.y - h * 0.75), Vector2(x + 190, size.y - h * 1.05), Vector2(x + 200 - w * 0.4, size.y - h * 0.7)]), color)
			var blink := fposmod(_t * 0.23 + r * 7.0, 1.0)
			if blink > 0.08 and k < 2: # 어둠 속의 눈 한 쌍
				var at := Vector2(x + 60 * r, size.y * (0.34 + 0.3 * r))
				var open := minf((blink - 0.08) * 14, 1.0)
				for d in [-13, 13]:
					draw_set_transform(at + Vector2(d, 0), 0, Vector2(1, open))
					draw_circle(Vector2.ZERO, 7.5, Color("f3d36a", 0.55 + 0.25 * k))
					draw_circle(Vector2(-1.5, 0), 3.2, Color("1a1030"))
				draw_set_transform(Vector2.ZERO)


## 꺼진 시뮬레이션 방: 격자무늬 벽과 바닥. 바닥은 니유의 발밑에 맞춘다
func _grid(size: Vector2, cam: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("0b1226"))
	var player := Game.main.player
	if player.is_on_floor() or _feet == 0.0:
		_feet = player.position.y
	var low := (_feet - cam.y) * Main.ZOOM + size.y / 2
	var line := Color("3fd8f0")
	var step := 96.0
	var wall := low - 74.0
	var x := fposmod(size.x / 2 - cam.x * Main.ZOOM, step) - step
	while x < size.x + step:
		draw_line(Vector2(x, 0), Vector2(x, wall), Color(line, 0.26), 2)
		x += step
	var y := wall
	while y > 0.0:
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(line, 0.26), 2)
		y -= step
	var sweep := fposmod(_t * 420.0, size.x + 900.0) - 450.0 # 벽을 훑고 지나가는 빛
	for i in 9:
		draw_rect(Rect2(sweep - 160 + i * 16, 0, 320 - i * 32, wall), Color(line, 0.012))
	draw_rect(Rect2(0, wall, size.x, size.y - wall), Color("101c38"))
	var eye := Vector2(size.x / 2, wall - 190)
	for i in range(-26, 27):
		var from := Vector2(size.x / 2 + i * step, wall)
		draw_line(from, eye + (from - eye) * 8.0, Color(line, 0.34), 2)
	for i in 9:
		var d := wall + 190.0 / (1.0 - i * 0.105) - 190.0
		draw_line(Vector2(0, d), Vector2(size.x, d), Color(line, 0.36), 2)
	draw_line(Vector2(0, wall), Vector2(size.x, wall), Color(line, 0.9), 4)
	draw_set_transform(Vector2((player.position.x - cam.x) * Main.ZOOM + size.x / 2, low), 0, Vector2(1, 0.2)) # 발밑의 빛
	for i in 6:
		draw_circle(Vector2.ZERO, 190 - i * 28, Color(line, 0.05 * player.modulate.a))
	draw_set_transform(Vector2.ZERO)


## 성: 아치창 너머의 밤하늘, 기둥, 늘어진 깃발
func _castle(size: Vector2, cam: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("3a2c52"))
	var step := 620.0
	var pace := 0.18
	var top := 90.0 - cam.y * 0.05
	var from := int(floor(cam.x * pace / step)) - 1
	for i in range(from, from + int(size.x / step) + 3):
		var x := i * step - cam.x * pace + 180
		for frame: Array in [[34.0, Color("251a3a")], [18.0, Color("5a4676")], [0.0, Color("27376a")]]:
			var g: float = frame[0]
			var arch := PackedVector2Array([Vector2(x - 130 - g, top + 640 + g)])
			for k in 17:
				arch.append(Vector2(x, top + 170) + Vector2.from_angle(PI + PI * k / 16) * Vector2(130 + g, 170 + g))
			arch.append(Vector2(x + 130 + g, top + 640 + g))
			draw_colored_polygon(arch, frame[1])
		if posmod(i, 3) == 1: # 창 너머의 달도 니유를 본다
			var at := Vector2(x, top + 230)
			draw_circle(at, 92, Color("fff3c4", 0.18))
			draw_circle(at, 74, Color("fff6dc"))
			var look := ((Game.main.player.center() - cam) * Main.ZOOM + size / 2 - at).limit_length(900) / 900 * 30
			draw_circle(at + look, 34, Color("e0412e"))
			draw_circle(at + look, 15, Color("2b0a14"))
			draw_circle(at + look + Vector2(-11, -12), 7, Color.WHITE)
		else:
			for k in 5:
				draw_circle(Vector2(x - 90 + 43 * k, top + 130 + 90 * fposmod(sin(i * 7.3 + k * 4.1) * 91.7, 1.0) * 2), 2.5, Color("dfe9ff", 0.8))
		draw_line(Vector2(x, top), Vector2(x, top + 640), Color("251a3a"), 12)
		draw_line(Vector2(x - 130, top + 330), Vector2(x + 130, top + 330), Color("251a3a"), 12)
	step = 760.0
	pace = 0.42
	from = int(floor(cam.x * pace / step)) - 1
	for i in range(from, from + int(size.x / step) + 3):
		var x := i * step - cam.x * pace + 60
		draw_rect(Rect2(x - 62, 0, 124, size.y), Color("2a1e40"))
		draw_rect(Rect2(x - 40, 0, 12, size.y), Color("362850"))
		draw_rect(Rect2(x + 8, 0, 12, size.y), Color("362850"))
		var sway := 8 * sin(_t * 0.9 + i)
		draw_colored_polygon(PackedVector2Array([Vector2(x + 250, 0), Vector2(x + 400, 0), Vector2(x + 400 + sway, 360), Vector2(x + 325 + sway, 310), Vector2(x + 250 + sway, 360)]), Color("6a1c40"))
		draw_set_transform(Vector2(x + 325 + sway * 0.5, 170), 0, Vector2(1, 0.62))
		draw_circle(Vector2.ZERO, 42, Color("c08a3a"))
		draw_circle(Vector2.ZERO, 17, Color("3a1030"))
		draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, size.y - 260, size.x, 260), Color(0.12, 0.07, 0.2, 0.35))
