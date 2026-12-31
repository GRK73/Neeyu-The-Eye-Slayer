extends "res://test/tale_check.gd"
## 노멀을 깼을 때의 연출과 실전 철문을 차례로 찍고 상태를 확인한다. godot --path game --fixed-fps 60 -s test/clear_shot.gd -- 폴더=… (방=camp 철문만, 다시 두 번째 클리어, 건너뛰기 Esc로)

var opt := {}
var game: Node

func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	dir = opt.get("폴더", "")
	await process_frame
	game = root.get_node("Game")
	game.keep = false
	game.saved.told = true
	game.saved.tale = true
	game.saved.cleared = opt.has("다시")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = opt.get("방", "boss3")
	root.add_child(main)
	await wait(90)
	if main.first_room == "camp":
		await gate()
	else:
		await clear()
	quit()

func doors() -> Array:
	return main.room.get_node("Doors").get_children()

func clear() -> void:
	while not main.room.done: # 시험용 F7로 마왕의 두 단계를 끝낸다
		main.player.invincible = 9.0
		main._cheat(KEY_F7)
		await wait(30)
	var had: int = game.saved.eyes
	var frames := 0
	var still := 0
	while still < 60 and frames < 2900:
		frames += 1
		await process_frame
		if frames % 34 == 0 and frames > int(opt.get("부터", "0")) and not opt.has("건너뛰기"):
			await snap()
		if opt.has("건너뛰기") and frames % 20 == 0 and (main.cut or main.tale):
			await key(KEY_ESCAPE)
		if (main.hud.talking() or main.tale) and frames % 26 == 0:
			await key(KEY_X)
		still = still + 1 if main.player.control and main.room.name == "Camp" and not main.hud.talking() and not main.tale and not main._moving else 0
	print("걸린 시간 %.1f초 · 방 %s · 조작 %s · 화면 정보 %s · 노멀 깸 %s · 잠김 연출 %s · 연출 남음 %s · 카메라 %s · 눈구슬 %d→%d · 니유 색 %s z %d" % [frames / 60.0, main.room.name, main.player.control, main.hud.visible, game.saved.cleared, main.sealed, main.cut, main._focus == Vector2.INF, had, game.saved.eyes, main.player.modulate, main.player.z_index])
	print("문 ", doors().map(func(d: Node) -> String: return "%s %s" % [d.kind, d.opened]))
	await gate()

func gate() -> void:
	var door: Node = doors().filter(func(d: Node) -> bool: return d.gate != null)[0]
	var size: Vector2 = main.player.rig.scale
	if not door.opened:
		main.player.place(door.position + Vector2(-60, 0))
		await wait(90)
		await snap()
		await key(KEY_UP)
		await wait(60)
		print("잠긴 문: 그대로 있음 ", main.room.name == "Camp", " 열린 정도 ", door.gate.gap)
		return
	main.player.place(door.position + Vector2(-420, 0))
	await wait(60)
	await snap()
	main.player.place(door.position + Vector2(-60, 0))
	for i in 3:
		await wait(26)
		await snap()
	await key(KEY_UP)
	for i in 7:
		await wait(17)
		await snap()
	await wait(80)
	await snap()
	print("나간 뒤: 방 ", main.room.name, " 실전 ", game.hard, " 조작 ", main.player.control, " 크기 ", main.player.rig.scale.abs().is_equal_approx(size.abs()), " z ", main.player.z_index, " 색 ", main.player.modulate, " 움직임 ", main.player.is_physics_processing())
