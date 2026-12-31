@tool
class_name SpawnPoint
extends Marker2D
## 몹이 나오는 자리. 편집기에서 옮기거나 복사하고, 오른쪽 속성 창에서 종류와 순서를 고른다.

@export_enum("basic", "worm", "laser", "wizard", "bat", "horn", "cry", "guard", "bomb", "spider", "flower", "bite", "captain", "knight", "archer", "warrior", "mage", "assassin", "boss1", "boss2", "boss3") var kind := "basic":
	set(v):
		kind = v
		queue_redraw()
@export_range(1, 5) var wave := 1: ## 몇 번째 무리에 나오는지
	set(v):
		wave = v
		queue_redraw()


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_string(ThemeDB.fallback_font, Vector2(-30, -14), "%s · %d" % [kind, wave], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("ffe14a"))
