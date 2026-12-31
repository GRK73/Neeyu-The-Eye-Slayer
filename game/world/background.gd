class_name Background
extends Node2D
## 겹겹이 다른 빠르기로 움직이는 밤 숲. 달은 눈이라서 니유를 눈으로 좇고 가끔 깜박인다.

const LAYERS := [["hills", 0.12, 40.0], ["trees_far", 0.26, -10.0], ["trees_near", 0.5, 30.0]] ## [그림, 카메라를 따라 움직이는 정도, 바닥에서 띄우는 높이]
var _tex := {}
var _t := 0.0
var _iris := Vector2.ZERO
var _feet := 0.0
var moon := -99 ## 하늘의 눈이 보이는 창을 하나로 정했을 때 그 번호
var dawn := 0.0 ## 아침이 밝은 정도. 마왕의 마지막 눈이 감긴 뒤(core/main.gd의 ending)와 그다음의 준비 장소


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
	modulate = main.room.mood.lerp(Color("fff4e4"), dawn)
	if main.room.theme == "castle" and dawn > 0.0:
		main.room.get_node("Back").modulate = Color(0.66, 0.69, 0.82).lerp(Color(1.0, 0.95, 0.88), dawn)
		main.room.get_node("Ground").modulate = Color.WHITE.lerp(Color(1.22, 1.1, 1.0), dawn)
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
	draw_rect(Rect2(Vector2.ZERO, size), Color("3a2c52").lerp(Color("a5808c"), dawn))
	var step := 620.0
	var pace := 0.18
	var top := 90.0 - cam.y * 0.05
	var from := int(floor(cam.x * pace / step)) - 1
	for i in range(from, from + int(size.x / step) + 3):
		var x := i * step - cam.x * pace + 180
		for frame: Array in [[34.0, Color("251a3a").lerp(Color("6a4a5c"), dawn)], [18.0, Color("5a4676").lerp(Color("d8b0a0"), dawn)], [0.0, Color("27376a").lerp(Color("ffd79a"), dawn)]]:
			var g: float = frame[0]
			var arch := PackedVector2Array([Vector2(x - 130 - g, top + 640 + g)])
			for k in 17:
				arch.append(Vector2(x, top + 170) + Vector2.from_angle(PI + PI * k / 16) * Vector2(130 + g, 170 + g))
			arch.append(Vector2(x + 130 + g, top + 640 + g))
			draw_colored_polygon(arch, frame[1])
		if dawn > 0.0: # 아래쪽은 더 밝고, 멀리 마을의 언덕이 보인다
			for k in 6:
				draw_rect(Rect2(x - 130, top + 320 + k * 54, 260, 320 - k * 54), Color(1.0, 0.96, 0.78, 0.1 * dawn))
		var seen := i == moon if moon > -99 else posmod(i, 3) == 1
		if not seen:
			_hills(x, top, i)
		if seen: # 창 너머의 달도 니유를 본다
			if dawn > 0.35: # 해가 떠오른다
				var up := smoothstep(0.35, 1.0, dawn)
				var sun := Vector2(x, top + 640 - 150 * up)
				for k in 5:
					draw_circle(sun, 124 - k * 14, Color(1.0, 0.86, 0.45, 0.09 * up))
				draw_circle(sun, 60, Color("fff0b4", up))
			_hills(x, top, i)
			var at := Vector2(x, top + 230)
			draw_circle(at, 92, Color("fff3c4", 0.18))
			draw_circle(at, 74, Color("fff6dc").lerp(Color("f6d2b0"), dawn))
			if dawn > 0.0:
				_shut_eye(at, smoothstep(0.02, 0.42, dawn))
				draw_line(Vector2(x, top), Vector2(x, top + 640), Color("251a3a").lerp(Color("6a4a5c"), dawn), 12)
				draw_line(Vector2(x - 130, top + 330), Vector2(x + 130, top + 330), Color("251a3a").lerp(Color("6a4a5c"), dawn), 12)
				continue
			var look := ((Game.main.player.center() - cam) * Main.ZOOM + size / 2 - at).limit_length(900) / 900 * 30
			draw_circle(at + look, 34, Color("e0412e"))
			draw_circle(at + look, 15, Color("2b0a14"))
			draw_circle(at + look + Vector2(-11, -12), 7, Color.WHITE)
		else:
			for k in 5:
				draw_circle(Vector2(x - 90 + 43 * k, top + 130 + 90 * fposmod(sin(i * 7.3 + k * 4.1) * 91.7, 1.0) * 2), 2.5, Color("dfe9ff", 0.8 * (1.0 - dawn)))
		draw_line(Vector2(x, top), Vector2(x, top + 640), Color("251a3a").lerp(Color("6a4a5c"), dawn), 12)
		draw_line(Vector2(x - 130, top + 330), Vector2(x + 130, top + 330), Color("251a3a").lerp(Color("6a4a5c"), dawn), 12)
	step = 760.0
	pace = 0.42
	from = int(floor(cam.x * pace / step)) - 1
	for i in range(from, from + int(size.x / step) + 3):
		var x := i * step - cam.x * pace + 60
		draw_rect(Rect2(x - 62, 0, 124, size.y), Color("2a1e40").lerp(Color("7c5a70"), dawn))
		draw_rect(Rect2(x - 40, 0, 12, size.y), Color("362850").lerp(Color("94707f"), dawn))
		draw_rect(Rect2(x + 8, 0, 12, size.y), Color("362850").lerp(Color("94707f"), dawn))
		var sway := 8 * sin(_t * 0.9 + i)
		draw_colored_polygon(PackedVector2Array([Vector2(x + 250, 0), Vector2(x + 400, 0), Vector2(x + 400 + sway, 360), Vector2(x + 325 + sway, 310), Vector2(x + 250 + sway, 360)]), Color("6a1c40").lerp(Color("c04a4e"), dawn))
		draw_set_transform(Vector2(x + 325 + sway * 0.5, 170), 0, Vector2(1, 0.62))
		draw_circle(Vector2.ZERO, 42, Color("c08a3a"))
		draw_circle(Vector2.ZERO, 17, Color("3a1030"))
		draw_set_transform(Vector2.ZERO)
	if dawn > 0.0:
		_beams(size, cam, top)
	draw_rect(Rect2(0, size.y - 260, size.x, 260), Color(0.12, 0.07, 0.2, 0.35 * (1.0 - 0.7 * dawn)))


## 창밖의 달이 눈을 감는다. shut 1이면 다 감았다
func _shut_eye(at: Vector2, shut: float) -> void:
	var line := Color("6a3040")
	if shut < 1.0:
		var look := ((Game.main.player.center() - Game.main.view_center()) * Main.ZOOM + get_viewport_rect().size / 2 - at).limit_length(900) / 900 * 30
		var open := 1.0 - shut
		draw_set_transform(at + look * open + Vector2(0, 14 * shut), 0, Vector2(1, maxf(open, 0.02)))
		draw_circle(Vector2.ZERO, 34, Color("e0412e"))
		draw_circle(Vector2.ZERO, 15, Color("2b0a14"))
		draw_circle(Vector2(-11, -12), 7, Color.WHITE)
		draw_set_transform(Vector2.ZERO)
	var lid := PackedVector2Array()
	for i in 17:
		var u := i / 8.0 - 1.0
		lid.append(at + Vector2(u * 50, lerpf(-40, 18, shut) * (1.0 - u * u) + 4))
	draw_polyline(lid, line, 7.0, true)
	if shut > 0.6:
		for i in 5:
			var p := lid[2 + i * 3]
			draw_line(p, p + Vector2((i - 2) * 6, 17) * smoothstep(0.6, 1.0, shut), line, 5.0, true)


## 알현실에서 하늘의 눈이 보이는 창이 깃발과 기둥에 가리지 않게 카메라를 둘 x. 가운데(mid)에서 slack보다 멀어지지 않는다
func frame_moon(mid: float, slack: float) -> float:
	var size := get_viewport_rect().size
	var room := Game.main.room
	var half := size.x / 2 / Main.ZOOM
	var best := -INF
	var spot := mid
	for step in range(-40, 41):
		var x := clampf(mid + clampf(step * 16.0, -maxf(slack, 0), maxf(slack, 0)), half, room.width() - half)
		var walls := [] # 가리는 것 [화면의 x, 반너비]
		for wall: float in [0.0, room.width()]:
			walls.append([(wall - x) * Main.ZOOM + size.x / 2, 128.0 * Main.ZOOM])
		for i in range(-2, 8):
			var at := i * 760.0 - x * 0.42 + 60
			walls.append_array([[at, 62.0], [at + 325, 82.0]])
		for p: Node in room.get_node("Back").get_children():
			if p is Sprite2D:
				walls.append([(p.position.x - x) * Main.ZOOM + size.x / 2, p.texture.get_width() * absf(p.scale.x) * Main.ZOOM / 2])
		for i in range(-2, 8):
			var at := i * 620.0 - x * 0.18 + 180
			if at < 200 or at > size.x - 200:
				continue
			var room_left: float = walls.map(func(w: Array) -> float: return absf(at - w[0]) - w[1]).min()
			var score := minf(room_left, 110.0) - absf(at - size.x / 2) * 0.02
			if score > best:
				best = score
				spot = x
				moon = i
	return spot


## 아침의 창밖: 겹친 언덕과 작은 지붕들
func _hills(x: float, top: float, i: int) -> void:
	if dawn <= 0.0:
		return
	for k in 2:
		var line := PackedVector2Array([Vector2(x - 130, top + 640)])
		for j in 14:
			var u := j / 13.0
			line.append(Vector2(x - 130 + 260 * u, top + 548 + k * 40 + 18 * sin(u * 4.0 + i * 1.7 + k * 2.2)))
		line.append(Vector2(x + 130, top + 640))
		draw_colored_polygon(line, Color([Color("d8b878"), Color("a8a868")][k], smoothstep(0.3, 0.9, dawn)))
	for k in 2:
		var at := Vector2(x - 66 + k * 112 + 16 * sin(i * 3.0), top + 588 + 10 * k)
		var a := smoothstep(0.5, 1.0, dawn)
		draw_rect(Rect2(at + Vector2(-17, 0), Vector2(34, 24)), Color("f4e2c0", a))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-25, 2), at + Vector2(0, -22), at + Vector2(25, 2)]), Color("b8583c", a))


## 창으로 비스듬히 들어오는 볕. 먼지가 떠다닌다
func _beams(size: Vector2, cam: Vector2, top: float) -> void:
	var from := int(floor(cam.x * 0.18 / 620.0)) - 1
	for i in range(from, from + int(size.x / 620.0) + 4):
		var x := i * 620.0 - cam.x * 0.18 + 180
		for k in 3:
			var g := 26.0 * k
			draw_colored_polygon(PackedVector2Array([Vector2(x - 120 + g, top + 60), Vector2(x + 120 - g, top + 60), Vector2(x - 170 - g, size.y), Vector2(x - 520 + g, size.y)]), Color(1.0, 0.9, 0.62, 0.055 * dawn))
		for k in 9:
			var u := fposmod(_t * 0.035 * (1 + k % 3) + k * 0.271, 1.0)
			var at := Vector2(x + 40 - 420 * u + 26 * sin(_t * 0.7 + k), top + 120 + (size.y - top - 160) * u)
			draw_circle(at, 2.2 + k % 3, Color(1.0, 0.96, 0.8, 0.5 * dawn * sin(u * PI)))
