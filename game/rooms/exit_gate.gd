class_name ExitGate
extends Node2D
## 실전으로 나가는 은신처의 철문. 노멀을 깨기 전에는 잠겨 있고, 풀린 뒤에는 다가가면 양쪽으로 갈라지며 불타는 바깥이 보인다. 문(door.gd)의 자식

const SIZE := 0.7
const HOLE := Rect2(-140, -308, 280, 308) ## 문틀 안쪽(줄이기 전 크기)
const WIDE := 112.0 ## 문짝이 한쪽으로 물러나는 만큼

var unlocked := false
var held := false ## 연출 중에는 니유가 멀어도 열려 있다
var shut := false ## 니유가 나간 뒤 닫는다
var gap := 0.0 ## 열린 정도 0~1
var _t := 0.0
var _alarm := 0.0
var _moving := false
var _view := TextureRect.new()
var _leaves: Array[TextureRect] = []
var _ash := Control.new()
var _over := Node2D.new()


func _ready() -> void:
	scale = Vector2.ONE * SIZE
	position.y = 3
	var back := _hole(-1) # 니유는 바깥 풍경과 문짝 사이로 걸어 들어간다
	_view.texture = load("res://world/art/exit_view.png")
	back.add_child(_view)
	_ash.draw.connect(_draw_ash)
	back.add_child(_ash)
	var front := _hole(0)
	for i in 2:
		var leaf := TextureRect.new()
		leaf.texture = load("res://world/art/exit_leaf.png")
		leaf.flip_h = i == 1
		front.add_child(leaf)
		_leaves.append(leaf)
	var frame := Sprite2D.new()
	frame.texture = load("res://world/art/exit_frame.png")
	frame.position.y = -210
	add_child(frame)
	_over.draw.connect(_draw_over)
	add_child(_over)


func _hole(z: int) -> Control:
	var c := Control.new()
	c.clip_contents = true
	c.position = HOLE.position
	c.size = HOLE.size
	c.z_index = z
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c


## 경고등이 돌고 걸쇠가 풀린다
func unlock() -> void:
	_alarm = 2.6
	Game.sfx("alarm", -5.0, 0.0)
	await get_tree().create_timer(0.95).timeout
	Game.sfx("latch", 0.0, 0.0)
	Game.shake(0.5)
	unlocked = true
	for x: float in [-70.0, 70.0]:
		Game.main.fx.puff(global_position + Vector2(x, 0), 0.9)
	await get_tree().create_timer(0.35).timeout
	held = true


func _process(delta: float) -> void:
	_t += delta
	_alarm = maxf(0.0, _alarm - delta)
	var player := Game.main.player
	var to := 1.0 if unlocked and not shut and (held or absf(player.global_position.x - global_position.x) < 290) else 0.0
	if to != gap and not _moving:
		_moving = true
		Game.sfx("shutter", -5.0, 0.03)
	gap = move_toward(gap, to, delta * (3.4 if shut else 1.5))
	if _moving and gap == to:
		_moving = false
		if to == 0.0:
			Game.sfx("latch", -6.0, 0.03)
			Game.shake(0.28)
	var k := smoothstep(0.0, 1.0, gap)
	var jolt := sin(_t * 70.0) * 1.2 if _moving else 0.0
	_leaves[0].position = Vector2(-WIDE * k, -1 + jolt)
	_leaves[1].position = Vector2(138 + WIDE * k, -1 - jolt)
	_view.position = Vector2(-40 + clampf((global_position.x - Game.main.view_center().x) * 0.05, -38, 38), -22) # 멀리 있는 것처럼 덜 움직인다
	_ash.queue_redraw()
	_over.queue_redraw()


func _draw_ash() -> void: # 바깥에 날리는 불티
	for i in 16:
		var u := fposmod(_t * (0.10 + 0.012 * (i % 5)) + i * 0.137, 1.0)
		var at := Vector2(fposmod(i * 53.0 + u * 90 + 14 * sin(_t * 1.7 + i), 280.0), 308 - u * 320)
		_ash.draw_circle(at, 1.6 + i % 3, Color(1.0, 0.72 + 0.2 * (i % 2), 0.3, 0.9 * sin(PI * u)))


func _draw_over() -> void:
	var k := smoothstep(0.0, 1.0, gap)
	if k > 0.01: # 바깥의 붉은 빛이 바닥으로 쏟아진다
		var w := 24 + WIDE * k
		var glow := Color(1.0, 0.56, 0.26, 0.30 * k * (0.92 + 0.08 * sin(_t * 9)))
		_over.draw_polygon(PackedVector2Array([Vector2(-w, -8), Vector2(w, -8), Vector2(w * 2.3, 34), Vector2(-w * 2.3, 34)]), PackedColorArray([glow, glow, Color(glow, 0), Color(glow, 0)]))
		for i in 5:
			_over.draw_rect(Rect2(-w, HOLE.position.y, w * 2, HOLE.size.y).grow(i * 9.0), Color(1.0, 0.55, 0.25, 0.025 * k))
	var busy := _alarm > 0.0 or _moving
	for x: float in [-130.0, 130.0]: # 경고등
		var at := Vector2(x, -347)
		var c := Color("ff3b30") if not unlocked else Color("ffb02a") if busy else Color("5dff9a")
		var on := (0.55 + 0.45 * sin(_t * 16.0)) if busy else 0.45 + 0.12 * sin(_t * 2.0) if not unlocked else 0.85
		_over.draw_set_transform(at, 0, Vector2(1, 1))
		_over.draw_circle(Vector2(0, -2), 11, Color(c, 0.35 + 0.65 * on))
		for i in 5:
			_over.draw_circle(Vector2(0, -2), 16 + i * 9, Color(c, 0.07 * on))
		if busy: # 도는 빛줄기
			var a := _t * 6.0 * signf(x)
			for d: float in [0.0, PI]:
				_over.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(a + d - 0.16) * 230, Vector2.from_angle(a + d + 0.16) * 230]), Color(c, 0.16))
		_over.draw_set_transform(Vector2.ZERO)
	var word := "바  깥" if unlocked else "잠  김"
	var color := Color("ffcf5a") if unlocked else Color("ff5a4a")
	var flick := 1.0 if fposmod(_t, 4.3) > 0.12 else 0.35
	var half := Game.font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x / 2
	_over.draw_string_outline(Game.font, Vector2(-half, -350), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, 12, Color(color, 0.18 * flick))
	_over.draw_string(Game.font, Vector2(-half, -350), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(color, flick))
