extends SceneTree
## 돌진 거리와, 돌진하는 동안 매 프레임 맞혀 봤을 때 다치는지 잰다. godot --headless --path game --fixed-fps 60 -s test/dash_check.gd
var game: Node
var p: Node
var t := 0
var from := 0.0
var tried := 0
var hurt_in := 0
var after := 0
func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	var main: Node = load("res://core/main.tscn").instantiate()
	main.first_room = "t2"
	root.add_child(main)
	p = main.player
func _physics_process(_d: float) -> bool:
	if p == null:
		return false
	t += 1
	if t == 40:
		from = p.position.x
		p._want.dash = 0.1
	if t > 41 and p.state == 2:
		tried += 1
		hurt_in += int(p.hurt(1, p.position.x + 50))
	if t == 80:
		print("돌진 거리 %.0f, 돌진 중 맞혀 본 %d프레임 가운데 다친 것 %d" % [p.position.x - from, tried, hurt_in])
		p.invincible = 0.0
		print("돌진이 끝난 뒤에는 다침: ", p.hurt(1, p.position.x + 50))
		return true
	return false
