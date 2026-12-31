@tool
class_name Tale
extends Node2D
## 준비 장소에 놓인 두루마리. 처음에 본 이야기를 다시 펼쳐 본다(story/prologue.gd)

var _near := false


func _ready() -> void:
	z_index = -1


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var p := Game.main.player
	_near = absf(p.position.x - position.x) < 70 and absf(p.position.y - position.y) < 60 and p.control
	queue_redraw()
	if _near and Input.is_action_just_pressed("interact"):
		Game.main.unroll()


func _draw() -> void:
	const LINE := Color("2a0e28")
	draw_rect(Rect2(-50, -58, 100, 14), LINE) # 받침대
	draw_rect(Rect2(-45, -54, 90, 7), Color("a8805a"))
	for x: float in [-34, 26]:
		draw_rect(Rect2(x - 3, -46, 14, 46), LINE)
		draw_rect(Rect2(x + 1, -46, 6, 43), Color("8a6278"))
	draw_rect(Rect2(-58, -86, 116, 14), LINE) # 두루마리
	draw_rect(Rect2(-54, -82, 108, 6), Color("7a3f22"))
	draw_rect(Rect2(-44, -96, 88, 36), LINE)
	draw_rect(Rect2(-39, -91, 78, 26), Color("e2c690"))
	draw_rect(Rect2(-39, -73, 78, 8), Color("c49c62"))
	draw_rect(Rect2(-7, -96, 14, 36), Color("a8261c"))
	if Engine.is_editor_hint():
		return
	var text := Game.key_text("interact") + "  두루마리 펼쳐 보기" if _near else "옛이야기"
	var w := Game.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
	var y := -206.0 if _near else -120.0
	draw_string_outline(Game.font, Vector2(-w / 2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, 10, Fx.LINE)
	draw_string(Game.font, Vector2(-w / 2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("ffe9a0") if _near else Color.WHITE)
