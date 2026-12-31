extends SceneTree
## 히트스톱과 흔들림이 실제로 몇 프레임 이어지는지 잰다. godot --headless --path game --fixed-fps 60 -s test/stop_check.gd
var game: Node
var n := 0
var list := []
func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	var main: Node = load("res://core/main.tscn").instantiate()
	main.first_room = "f1"
	root.add_child(main)
func _physics_process(_d: float) -> bool:
	if game and n == 60:
		n += 1
		game.hitstop(0.1)
		game.shake(0.6)
	return false
func _process(_d: float) -> bool:
	if n != 60:
		n += 1
	if n > 62:
		list.append("%.2f/%.2f" % [Engine.time_scale, game.trauma])
	if n > 85:
		print("프레임마다 속도/흔들림: ", list)
		return true
	return false
