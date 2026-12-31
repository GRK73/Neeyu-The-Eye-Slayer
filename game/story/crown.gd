class_name Crown
extends Node2D
## 마왕이 사라진 자리에 떨어지는 왕관. 두 번 튀고 옆으로 눕는다

var floor_y := 0.0
var _speed := Vector2(60, -260)
var _spin := 2.4
var _bounces := 0


func _process(delta: float) -> void:
	if _bounces >= 3:
		return
	_speed.y += 1500 * delta
	position += _speed * delta
	rotation += _spin * delta
	if position.y >= floor_y and _speed.y > 0:
		position.y = floor_y
		_bounces += 1
		_speed = Vector2(_speed.x * 0.6, -_speed.y * 0.42)
		_spin *= 0.5
		Game.sfx("clang", -8.0 - _bounces * 5.0, 0.0, 1.5 + 0.2 * _bounces)
		if _bounces >= 3:
			create_tween().tween_property(self, "rotation", 0.32, 0.12)


func _draw() -> void:
	var shape := PackedVector2Array([Vector2(-44, 0), Vector2(-48, -44), Vector2(-24, -22), Vector2(0, -58), Vector2(24, -22), Vector2(48, -44), Vector2(44, 0)])
	draw_colored_polygon(shape, Color("ffc83a"))
	draw_rect(Rect2(-44, -13, 88, 6), Color("e09a20"))
	draw_circle(Vector2(0, -24), 7, Color("ff3a5a"))
	shape.append(shape[0])
	shape.append(shape[1])
	draw_polyline(shape, Fx.LINE, 7, true)
	for p in [shape[1], shape[3], shape[5]]:
		draw_circle(p, 8, Fx.LINE)
		draw_circle(p, 4.5, Color("ffe9a0"))
