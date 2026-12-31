@tool
extends Node2D
## 유닛 그림 묶음. 처음 투명해질 때 한 장으로 합치기를 켜서, 겹친 부위가 비치지 않게 사라진다.
## 합치기를 켰다가 끄면 흰 사각형이 남는 문제가 있어(Godot 4.7.2), 한 번 켜면 그대로 둔다.

var _grouped := false

@export_range(0.0, 1.0) var fade := 1.0:
	set(value):
		if value > 0.995: # 동작을 섞을 때 생기는 아주 작은 오차는 무시
			value = 1.0
		if value == fade:
			return
		fade = value
		if not _grouped:
			_grouped = true
			RenderingServer.canvas_item_set_canvas_group_mode(get_canvas_item(), RenderingServer.CANVAS_GROUP_MODE_TRANSPARENT, 10.0, true, 10.0, false)
		self_modulate.a = fade
