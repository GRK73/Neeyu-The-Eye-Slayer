class_name ChargeArt
extends Node2D
## 활시위를 당기는 동안 화살 끝에 모이는 빛. 다 차면 고리가 뛰고, 날아갈 길이 옅게 보인다.

var rate := -1.0 ## 0~1. 음수면 안 보인다
var facing := 1
var _t := 0.0


func _process(delta: float) -> void:
	visible = rate >= Player.CHARGE_MIN
	if visible:
		_t += delta
		queue_redraw()


func _draw() -> void:
	var u := inverse_lerp(Player.CHARGE_MIN, 1.0, rate)
	var full := rate >= 1.0
	var tint := Color("ffd23a") if full else Color("ffe9a0")
	var at := Vector2(facing * 82, 0)
	if full:
		draw_line(at, at + Vector2(facing * 760, 0), Color(tint, 0.16 + 0.08 * sin(_t * 26)), 5)
	for i in 7: # 빛줄기가 화살 끝으로 빨려 든다
		var a := i * TAU / 7 + 0.7
		var k := fposmod(_t * 2.6 + i * 0.37, 1.0)
		var from := at + Vector2.from_angle(a) * lerpf(64, 12, k)
		draw_line(from, from + Vector2.from_angle(a) * 16 * (1 - k), Color(tint, k * (0.4 + 0.6 * u)), 4)
	var r := lerpf(6, 13, u) + (2.5 * sin(_t * 30) if full else 0.0)
	draw_circle(at, r + 4, Fx.LINE)
	draw_circle(at, r, tint)
	draw_circle(at, r * 0.5, Color.WHITE)
	if full:
		var q := fposmod(_t * 2.2, 1.0)
		draw_arc(at, 14 + 30 * q, 0, TAU, 28, Color(tint, 1 - q), 5 * (1 - q) + 1)
