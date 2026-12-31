extends SceneTree
## 구덩이에 여러 모습으로 빠뜨려 보고, 구멍 바깥 땅에서 나오는지 본다. godot --headless --path game --fixed-fps 60 -s test/pit_check.gd
const ROOMS := {f6 = [[19, 22], [36, 39]], t5 = [[18, 21], [29, 32], [40, 43]]}
var game: Node
var main: Node
var p: Node
var t := 0
var list: Array = []
var bad := 0
var out := 0.0
var id := "f6"

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		id = a
	await process_frame
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = id
	root.add_child(main)
	p = main.player
	main.room.done = true
	for pit: Array in ROOMS[id]:
		for side: int in [-1, 1]: # 왼쪽 땅에서 / 오른쪽 땅에서
			for look: int in [1, -1]: # 구멍을 보며 / 등지고
				for how: String in ["걸어서", "끝에 걸친 채"]:
					list.append([pit, side, look, how])

func _physics_process(_d: float) -> bool:
	if p == null:
		return false
	t += 1
	var c: Array = list[0]
	var side: int = c[1]
	var edge: float = (c[0][0] if side < 0 else c[0][1]) * 64.0
	if t == 1:
		game.hp = game.max_hp if "max_hp" in game else 100.0
		p.revive()
		p.invincible = 0.0
		p.place(Vector2(edge + side * 200, 14.5 * 64))
	if t == 30: # 땅끝까지 와서 선 뒤
		p.position.x = edge + side * (6 if c[3] == "걸어서" else 60)
	if t == 34 and c[3] != "걸어서":
		p.position.x = edge - side * 12
	if t == 40:
		p.position = Vector2((c[0][0] + c[0][1]) * 32.0, main.room.bottom() + 40)
		p._face(-side * c[2])
	if t > 41 and out == 0.0 and p.position.y < main.room.bottom():
		out = p.position.x
	if t == 90:
		var gap: float = (p.position.x - edge) * side
		var ok: bool = gap > 30 and p.is_on_floor() and p.position.y < main.room.bottom() - 60
		bad += int(not ok)
		print("%s 구덩이 %s %s쪽 땅, %s, %s: 나온 곳 %.0f, 멈춘 곳은 구멍에서 %.0f %s" % [id, c[0], "왼" if side < 0 else "오른", c[3], "구멍을 보며" if c[2] > 0 else "등지고", (out - edge) * side, gap, "" if ok else "← 잘못"])
		out = 0.0
		t = 0
		list.pop_front()
		if list.is_empty():
			print(id, " 잘못 나온 것 ", bad)
			return true
	return false
