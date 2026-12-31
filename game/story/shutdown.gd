class_name Shutdown
extends Control
## 노멀의 마왕을 쓰러뜨린 순간: 화면이 멈추고 지직거리다가, 알현실이 조각조각 꺼지고 격자무늬 방이 드러난다. Esc로 건너뛴다

signal finished

const LINES := [["표적 : 마왕", "소멸"], ["전투 기록", "저장 완료"], ["기억을 본체로", ""]]

var _clock := 0.0
var _told := -1.0 ## 글이 나온 지 얼마나 지났나
var _over := false
var _tween: Tween
var _mat := ShaderMaterial.new()


func start(shot: Texture2D, focus: Vector2) -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var sheet := ColorRect.new()
	sheet.show_behind_parent = true
	sheet.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_mat.shader = load("res://story/shutdown.gdshader")
	_mat.set_shader_parameter("shot", shot)
	_mat.set_shader_parameter("focus", focus)
	_mat.set_shader_parameter("glitch", 0.0)
	_mat.set_shader_parameter("gone", 0.0)
	sheet.material = _mat
	add_child(sheet)
	_tween = create_tween()
	_tween.tween_interval(0.55) # 아무 일도 없이 멈춰 있다
	_zap(0.7, 0.12)
	_zap(0.0, 0.10)
	_tween.tween_interval(0.42)
	_zap(1.0, 0.10)
	_zap(0.25, 0.25)
	_tween.tween_interval(0.25)
	_zap(1.0, 0.45)
	_tween.tween_callback(Game.sfx.bind("unload", 0.0, 0.0))
	_tween.tween_property(_mat, "shader_parameter/gone", 1.0, 2.7).from(0.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_interval(0.7) # 텅 빈 격자무늬 방에 혼자 서 있다
	_tween.tween_callback(func() -> void: _told = 0.0)
	_tween.tween_interval(4.3)
	_tween.tween_callback(skip)


func _zap(to: float, seconds: float) -> void:
	if to > 0.5:
		_tween.tween_callback(Game.sfx.bind("glitch", -4.0, 0.12))
	_tween.tween_property(_mat, "shader_parameter/glitch", to, seconds)


func skip() -> void:
	if _over:
		return
	_over = true
	_tween.kill()
	finished.emit()


func _process(delta: float) -> void:
	_clock += delta
	_mat.set_shader_parameter("clock", _clock)
	if _told >= 0.0:
		var was := int(_told / 0.55)
		_told += delta
		if int(_told / 0.55) != was and _told < 2.4:
			Game.sfx("pop", -12.0, 0.0)
	queue_redraw()


func _draw() -> void:
	if _told < 0.0:
		return
	var f := Game.font
	var mid := Vector2(size.x / 2, size.y * 0.30)
	var a := clampf(_told * 4.0, 0.0, 1.0)
	var box := Rect2(mid + Vector2(-560, -130) * Vector2(a, 1), Vector2(1120 * a, 330))
	draw_rect(box, Color(0.02, 0.07, 0.13, 0.86))
	draw_rect(box, Color("63f0ff", 0.9), false, 3)
	for c: Vector2 in [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]:
		draw_rect(Rect2(c - Vector2(7, 7), Vector2(14, 14)), Color("63f0ff"))
	if a < 1.0:
		return
	var head := "전투 시뮬레이션 종료".left(int((_told - 0.25) * 22.0))
	var w := f.get_string_size("전투 시뮬레이션 종료", HORIZONTAL_ALIGNMENT_LEFT, -1, 82).x
	var jump := Vector2(randf_range(-9, 9), 0) if _told < 0.9 and randf() < 0.3 else Vector2.ZERO
	draw_string(f, mid + Vector2(-w / 2 - 4, -26) + jump, head, HORIZONTAL_ALIGNMENT_LEFT, -1, 82, Color("ff4a6a", 0.6))
	draw_string(f, mid + Vector2(-w / 2 + 4, -26) - jump, head, HORIZONTAL_ALIGNMENT_LEFT, -1, 82, Color("2ad0ff", 0.6))
	draw_string(f, mid + Vector2(-w / 2, -26), head, HORIZONTAL_ALIGNMENT_LEFT, -1, 82, Color.WHITE)
	for i in LINES.size():
		var u := _told - 1.1 - i * 0.55
		if u < 0.0:
			break
		var y := mid.y + 48 + i * 48
		draw_string(f, Vector2(mid.x - 330, y), LINES[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("9fe9ff"))
		if i < 2:
			draw_string(f, Vector2(mid.x + 120, y), LINES[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("7dffb0"))
		else:
			draw_rect(Rect2(mid.x + 60, y - 24, 270, 24), Color("63f0ff"), false, 2)
			draw_rect(Rect2(mid.x + 65, y - 19, 260 * clampf(u / 1.7, 0, 1), 14), Color("63f0ff"))
