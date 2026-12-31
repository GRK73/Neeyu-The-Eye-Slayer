@tool
class_name Booth
extends Node2D
## 준비 장소의 성장 장치. 눈구슬을 넣으면 새 기체가 영영 강해진다(core/growth.gd).

@export var id := "power"
var _near := false
var _t := 0.0
var _bump := 0.0
var _icon: Texture2D


func _ready() -> void:
	z_index = 1
	_t = position.x * 0.01
	var art := Sprite2D.new()
	art.texture = load("res://world/art/booth.png")
	art.position = Vector2(0, -art.texture.get_height() / 2.0 + 4)
	art.show_behind_parent = true
	add_child(art)
	_icon = load("res://world/art/g_%s.png" % id)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_t += delta
	_bump = maxf(0.0, _bump - delta * 3.0)
	var p := Game.main.player
	_near = absf(p.position.x - position.x) < 62 and absf(p.position.y - position.y) < 60 and p.control
	queue_redraw()
	if _near and Input.is_action_just_pressed("interact"):
		if Growth.buy(id):
			_bump = 1.0
			p.equip(Game.weapon)
			Game.main.fx.star(position + Vector2(0, -120), 1.4, Color("d9b8ff"))
			Game.main.fx.burst(position + Vector2(0, -120), Color("b98cff"), 18)
			Game.sfx("clang", -4.0, 0.02)
			Game.sfx("heal", -4.0, 0.02)
		else:
			Game.main.fx.say(position + Vector2(0, -300), "이미 끝까지 올렸다" if Growth.price(id) < 0 else "눈구슬이 모자라다", Color("ff9a9a"))
			Game.sfx("clang", -12.0)


func _draw() -> void:
	if Engine.is_editor_hint() or _icon == null:
		return
	var s := Vector2.ONE * (62 + 26 * _bump)
	draw_texture_rect(_icon, Rect2(Vector2(0, -128 + 4 * sin(_t * 2.6)) - s / 2, s), false)
	var info: Array = Growth.LIST[id]
	var now: int = Game.grown(id)
	var most: int = info[2].size()
	for i in most: # 올린 단계
		var at := Vector2((i - (most - 1) / 2.0) * 17, -20)
		draw_circle(at, 7.5, Fx.LINE)
		draw_circle(at, 5, Color("c98cff") if i < now else Color("4a4066"))
	var cost := Growth.price(id)
	var tint := Color("9aa4c4") if cost < 0 else Color("d9b8ff") if Game.saved.eyes >= cost else Color("ff9a9a")
	var tag := "완성" if cost < 0 else "눈구슬 %d" % cost
	_line(info[0], -180, 22, Color("ffe9a0") if _near else Color.WHITE)
	if _near: # 설명은 옆 장치의 이름과 겹치지 않게 이름들보다 위에 띄운다
		_line(info[1], -226, 25, Color("e6f4ff"))
		_line("%s   %s" % [Game.key_text("interact"), tag] if cost >= 0 else tag, -264, 28, tint)


func _line(text: String, y: float, px: int, color: Color) -> void:
	var w := Game.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string_outline(Game.font, Vector2(-w / 2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 10, Fx.LINE)
	draw_string(Game.font, Vector2(-w / 2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)
