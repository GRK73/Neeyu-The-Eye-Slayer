class_name Villager
extends Node2D
## 실전을 끝낸 뒤 준비 장소에 나와 있는 마을 눈까리. 니유가 다가오면 돌아보고 두 손을 들며 한마디 한다. 그림은 art/story/scroll.py의 PEOPLE

## [그림, x칸, 크기, [하는 말 …]]
const ALL := [
	["hat", 10.4, 0.62, ["니유! 오늘은 볕이 참 좋구나.", "지붕을 새로 올렸단다. 구경하러 오렴.", "밤에 불을 끄고 자 본 게 얼마 만인지."]],
	["kid", 16.2, 0.5, ["나도 크면 니유처럼 될래!", "하늘에 뜬 눈, 이제 안 무서워!", "니유, 이따가 술래잡기하자!"]],
	["hood", 47.6, 0.62, ["네 덕분에 다시 밭을 갈 수 있게 됐어.", "빵을 구웠는데… 인형도 빵을 먹니?", "몸은 좀 어때? 삐걱거리면 바로 말해."]],
	["smith", 62.0, 0.62, ["철문은 열어 뒀어. 이제 잠글 일이 없거든.", "잔당이 아직 남아 있어. 심심하면 다녀와.", "그 기체, 끝까지 버텨 줬구나. 내가 만들었지만 대단해."]],
]
const CELL := 200.0

var who := "hat"
var lines: Array = []
var _tex: Texture2D
var _clock := randf() * 5.0
var _near := false
var _said := -1
var _pop := 0.0
var _side := -1.0


## 방의 땅 위에 모두 세운다
static func gather(room: Room) -> void:
	for one: Array in ALL:
		var v := Villager.new()
		v.who = one[0]
		v.lines = one[3]
		v.scale = Vector2.ONE * one[2]
		var x: float = one[1] * 64.0
		var ground := room.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x, 420), Vector2(x, room.bottom()), 1))
		v.position = Vector2(x, ground.position.y if ground else 17 * 64.0)
		v.z_index = -1
		room.add_child(v)


func _ready() -> void:
	_tex = load("res://world/art/folk_%s.png" % who)


func _process(delta: float) -> void:
	_clock += delta
	var p := Game.main.player
	var gap := p.position.x - position.x
	var near := absf(gap) < 120 and absf(p.position.y - position.y) < 160 and not Game.main.hud.talking()
	if near and not _near:
		_said = (_said + 1) % lines.size()
		Game.sfx("pop", -14.0, 0.1, 1.2)
	_near = near
	if near:
		_side = signf(gap) if gap else _side
	_pop = move_toward(_pop, float(near), delta * 7.0)
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2(0, 1), 0, Vector2(1, 0.16))
	draw_circle(Vector2.ZERO, 54, Color(0.05, 0.02, 0.1, 0.3))
	var hop := absf(sin(_clock * 9.0)) * 13.0 * _pop
	var breath := 1.0 + 0.018 * sin(_clock * 2.6)
	var pose := 2 if _near else 1 if fmod(_clock, 3.7) < 0.13 else 0
	draw_set_transform(Vector2(0, -hop), 0, Vector2(-_side * (2.0 - breath), breath))
	draw_texture_rect_region(_tex, Rect2(-CELL / 2, 12 - CELL, CELL, CELL), Rect2(pose * CELL, 0, CELL, CELL))
	if _pop <= 0.0 or _said < 0:
		return
	var px := 25
	var f := Game.font
	var w := f.get_string_size(lines[_said], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_set_transform(Vector2(0, -188 - 26 / scale.y), 0, Vector2.ONE * _pop / scale.x)
	var box := Rect2(-w / 2 - 20, -40, w + 40, 48)
	var tail := PackedVector2Array([Vector2(-11, 7), Vector2(11, 7), Vector2(0, 22)])
	draw_rect(box.grow(5), Fx.LINE)
	draw_colored_polygon(PackedVector2Array([Vector2(-19, 8), Vector2(19, 8), Vector2(0, 31)]), Fx.LINE)
	draw_rect(box, Color("fff6e6"))
	draw_colored_polygon(tail, Color("fff6e6"))
	draw_string(f, Vector2(-w / 2, -8), lines[_said], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("3a1a30"))
