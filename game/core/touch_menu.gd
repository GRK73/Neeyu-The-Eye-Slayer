class_name TouchMenu
extends Control
## 휴대폰의 멈춤 화면. 키 설정(key_menu.gd) 대신 큰 단추 몇 개만 있다

var _items: Array = [] ## [[글, 할 일], …]


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	get_tree().paused = true
	Game.sfx("pop", -8.0, 0.0)
	_items = [["계속하기", close]]
	if Game.main.room.held:
		_items.append(["훈련 건너뛰기", func() -> void:
			close()
			Game.main.trained()
			Game.main.go("camp", "camp")])
	if OS.has_feature("web") and JavaScriptBridge.eval("!!document.documentElement.requestFullscreen && !matchMedia('(display-mode: fullscreen), (display-mode: standalone)').matches"):
		_items.append(["전체 화면 켜기 · 끄기", func() -> void:
			JavaScriptBridge.eval("window.neeyuFull && window.neeyuFull(true)")
			close()])


func close() -> void:
	get_tree().paused = false
	Game.sfx("pop", -8.0, 0.0, 0.8)
	queue_free()


func _rect(i: int) -> Rect2:
	var tall := 118.0 * _items.size()
	return Rect2(size.x / 2 - 300, size.y / 2 - tall / 2 + 40 + i * 118, 600, 96)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenDrag or event is InputEventMouse:
		return
	get_viewport().set_input_as_handled()
	if event is InputEventScreenTouch and event.pressed:
		for i in _items.size():
			if _rect(i).has_point(event.position):
				_items[i][1].call()
				return
	elif event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		close()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.02, 0.1, 0.72))
	var top := _rect(0).position.y
	_text(Vector2(size.x / 2, top - 50), "멈춤", 64)
	for i in _items.size():
		var r := _rect(i)
		draw_rect(r.grow(5), Fx.LINE)
		draw_rect(r, Color("5a4690") if i == 0 else Color("40336a"))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 6)), Color("8ff0ff") if i == 0 else Color("6a5a98"))
		_text(r.get_center() + Vector2(0, 14), _items[i][0], 38)


func _text(at: Vector2, text: String, px: int) -> void:
	at.x -= Game.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2
	draw_string_outline(Game.font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(px * 0.3), Fx.LINE)
	draw_string(Game.font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color.WHITE)
