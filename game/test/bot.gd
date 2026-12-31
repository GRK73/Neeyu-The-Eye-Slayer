extends SceneTree
## 자동으로 플레이하며 화면을 찍는다. godot --path game --fixed-fps 60 -s test/bot.gd -- 방=r1 초=20 폴더=… 간격=0.5 [무적]
## 가장 가까운 몹에게 다가가 베고, 방이 비면 문으로 간다.

var opt := {}
var brain: RefCounted = load("res://test/dodge.gd").new()
var dodging := false
var t := 0.0
var shot := 0
var held := {}
var log := {}
var game: Node # -s로 실행한 스크립트에서는 자동 로드 이름을 바로 쓸 수 없다
var stuck := 0.0
var last_x := 0.0
var rooms := []
var climbing := false
var aim := Vector2.ZERO
var tries := {} # 상점에서 산 것
var start_stage := 1
var anchor := Vector2.ZERO # 한자리에 오래 머물면 벗어난다
var anchor_at := 0.0
var escape := 0.0
var escape_dir := 1
var anchor_kills := 0
var began := Time.get_ticks_msec()
var entered := [0.0, 100.0]
var frames := [0, 0] # 전체, 멈추거나 느린 것


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true) # 시험 창이 쓰던 키보드를 가로채지 않게
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	await process_frame
	game = root.get_node("Game")
	if opt.has("성장"): # 영구 성장을 이만큼(0~1) 해 둔 셈 친다
		var list: Dictionary = load("res://core/growth.gd").LIST
		for id: String in list:
			game.saved.grown[id] = int(round(list[id][2].size() * float(opt["성장"])))
	game.saved.told = true
	if opt.has("상대"): # 상대 하나와 끝까지 싸우고 빈틈을 잰다
		game.trial = opt["상대"]
		opt["방"] = opt["상대"] if String(opt["상대"]).begins_with("boss") else "elite" + opt.get("장", "1")
	var main: Node = load("res://core/main.tscn").instantiate()
	main.first_room = opt.get("방", "camp")
	root.add_child(main)
	if opt.has("보상"):
		main.room.reward = opt["보상"]
	if opt.has("무기"):
		game.weapon = opt["무기"]
		main.player.equip(game.weapon)
	if opt.has("성장"):
		return
	game.level = int(opt.get("강화", "0"))
	if opt.has("무기2"):
		game.bag.append({id = opt["무기2"], level = game.level, wait = 0.0})
	game.potions = int(opt.get("물약", "0"))
	game.hard = opt.has("하드")
	if game.hard: # 실전으로 들어온 것처럼 그 방을 다시 연다
		game.step -= 1
		game.seen.clear()
		main._enter.call_deferred(main.first_room, "")
		game.step += 1
	game.coins = int(opt.get("금화", "0"))
	game.power = float(opt.get("힘", "1"))
	game.max_hp = float(opt.get("체력", "100"))
	game.hp = game.max_hp
	if opt.has("칸"): # 그 장의 몇 번째 방에 있는 셈 칠지
		game.step = int(opt["칸"])
	start_stage = game.stage


var gaps := [] # 공격 사이에 마음 놓고 때릴 수 있던 시간들
var gap := 0.0
var lost := 0.0
var struck := 0
var dealt := 0.0
var foe_hp := 0.0
var in_gap := 0.0

func measure(main: Node, delta: float) -> bool:
	if game.hp < game.max_hp and opt.has("무적"):
		lost += game.max_hp - game.hp
		struck += 1
	var foes: Array = main.room.alive.filter(func(m: Node) -> bool: return "move" in m)
	var free := false
	if not foes.is_empty():
		var b: Node = foes[0]
		free = b.mode != b.ATTACK and b.mode != b.SPAWN and get_nodes_in_group("dangers").is_empty()
		if foe_hp > b.hp:
			dealt += foe_hp - b.hp
			in_gap += foe_hp - b.hp if free else 0.0
		foe_hp = b.hp
	if free:
		gap += delta
	elif gap > 0.0:
		if gap > 0.1:
			gaps.append(gap)
		gap = 0.0
	if main.room.done or main.hud.over or t > float(opt.get("초", "300")) or Time.get_ticks_msec() - began > float(opt.get("한도", "50")) * 1000:
		var sum: float = gaps.reduce(func(a: float, g: float) -> float: return a + g, 0.0)
		print("%-9s %-7s %s %3.0f초 · 빈틈 평균 %.1f초(가장 긴 것 %.1f) %d번, 전체의 %2.0f%% · 피해의 %2.0f%%를 빈틈에 · 맞은 횟수 %d, 잃은 체력 %.0f" % [opt["상대"], game.weapon, "이김" if main.room.done and game.hp > 0 else "못 끝냄(남은 %.0f%%)" % (100.0 * foe_hp / foes[0].info.hp if foes else 0.0), main.room.time, sum / maxi(1, gaps.size()), gaps.max() if gaps else 0.0, gaps.size(), 100 * sum / maxf(1, main.room.time), 100 * in_gap / maxf(1, dealt), struck, lost])
		return true
	return false


func press(action: String, down := true) -> void:
	if held.get(action, false) == down and Input.is_action_pressed(action) == down: # 창이 포커스를 잃으면 엔진이 키를 떼어 버린다
		return
	held[action] = down
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)


var again := {} # 다음 프레임에 다시 누를 키
var ready_at := {}


func tap(action: String) -> void:
	if t < ready_at.get(action, 0.0):
		return
	ready_at[action] = t + 0.13
	if held.get(action, false): # 떼고 나서 다음 프레임에 누른다
		press(action, false)
		again[action] = true
	else:
		press(action, true)


func _physics_process(delta: float) -> bool:
	t += delta
	if game == null or game.main == null or game.main.room == null:
		return false
	var main: Node = game.main
	var p: Node = main.player
	if opt.has("상대") and measure(main, delta):
		return true
	if opt.has("스킬마구"):
		game.skill_wait = 0.0
	if opt.has("무적"):
		game.hp = game.max_hp
	if rooms.is_empty() or rooms[-1][0] != main.room.title:
		if not rooms.is_empty():
			rooms[-1][1] = "%d초 체력%+d" % [t - entered[0], game.hp - entered[1]]
		entered = [t, game.hp]
		rooms.append([main.room.title, ""])
	if t > float(opt.get("초", "10")) or Time.get_ticks_msec() - began > float(opt.get("한도", "999")) * 1000 or opt.has("한장") and game.stage != start_stage or main.hud.win and not opt.has("끝화면") or main.hud.over and opt.has("죽으면끝"):
		print("%s 방 " % opt.get("이름", ""), rooms, " | ", int(t), "초 체력 ", roundi(game.hp), "/", int(game.max_hp), " 힘 ", game.power, " 금화 ", game.coins, " 무기 ", game.weapon, "+", game.level, " 가방 ", game.bag.map(func(b: Dictionary) -> String: return "%s+%d" % [b.id, b.level]), " 물약 ", game.potions, " 구슬 ", game.gems, " 처치 ", game.kills, " 멈춤 %d%%" % (100.0 * frames[1] / maxi(1, frames[0])), " 남은 몹 ", main.room.alive.map(func(m: Node) -> String: return "%s(%d,%d)" % [m.kind, m.position.x / 64, m.position.y / 64]))
		return true
	if opt.has("기록") and int(t * 60) % 6 == 0:
		print("%.2f  x %.0f  y %.0f  vy %.0f  상태 %d %s 바닥 %s" % [t, p.position.x, p.position.y, p.velocity.y, p.state, p.rig.current, p.is_on_floor()])
	if opt.has("실전") and main.room.name == "Camp" and game.saved.cleared and not main.hud.talking():
		opt["문"] = "2"
	elif opt.has("실전") and main.room.name != "Camp":
		opt["문"] = "0"
	if main.hud.win or main.hud.talking() or main.tale: # 엔딩과 대화 넘기기
		press("attack", false)
		tap("attack")
		return false
	if opt.has("위치") and int(t * 60) % 150 == 0:
		print("%s %.0f초 니유(%.1f,%.1f) 상태%d %s 오르기%s 목표(%.1f,%.1f) 몹 %s" % [opt.get("이름", ""), t, p.position.x / 64, p.position.y / 64, p.state, p.rig.current, climbing, aim.x / 64, aim.y / 64, main.room.alive.map(func(m: Node) -> String: return "%s(%.1f,%.1f)" % [m.kind, m.position.x / 64, m.position.y / 64])])
	if opt.has("피하기") and main.room.alive.any(func(m: Node) -> bool: return "move" in m) and brain.play(main, p): # 군단장·보스의 예고가 보이면 피하는 것이 먼저다
		dodging = true
		if p.state == 0 and int(t * 60) % 12 == 0 and main.room.alive.any(func(m: Node) -> bool: return absf(m.position.x - p.position.x) < 200 and signf(m.position.x - p.position.x) == p.facing):
			tap("attack")
		else:
			press("attack", false)
		return false
	if dodging:
		dodging = false
		brain.rest()
		for a: String in ["left", "right", "jump", "dash"]:
			held[a] = false
	if opt.has("조작"):
		script_keys()
	else:
		play(main, p, delta)
	return false


## 정해 둔 순서대로 키를 누른다: 조작=0.5:right+,1.2:jump,…
func script_keys() -> void:
	for step: String in String(opt["조작"]).split(","):
		var at := float(step.get_slice(":", 0))
		var key := step.get_slice(":", 1)
		if t >= at and not log.has(step):
			log[step] = true
			if key.ends_with("+"):
				press(key.trim_suffix("+"))
			elif key.ends_with("-"):
				press(key.trim_suffix("-"), false)
			else:
				tap(key)


func play(main: Node, p: Node, delta: float) -> void:
	for key: String in again:
		press(key, true)
	var pressed := again.duplicate()
	again.clear()
	if p.is_on_floor() and t > ready_at.get("jump", 0.0):
		press("jump", false)
	press("skill", false)
	press("swap", false)
	press("potion", false)
	if not pressed.has("attack"):
		press("attack", false)
	press("dash", false)
	press("interact", false)
	press("down", false)
	if p.position.distance_to(anchor) > 260 or game.kills != anchor_kills or main.room.alive.any(func(m: Node) -> bool: return m.kind.begins_with("boss")) or main.room.alive.is_empty() and not main.room.done:
		anchor = p.position
		anchor_at = t
		anchor_kills = game.kills
	elif t - anchor_at > 5.0 and escape <= 0.0:
		escape = 1.6
		escape_dir = 1 if randf() < 0.5 else -1
		anchor_at = t
	if escape > 0.0:
		escape -= delta
		press("right", escape_dir > 0)
		press("left", escape_dir < 0)
		if p.is_on_floor():
			if escape > 1.2 and p._on_platform():
				press("down")
				tap("jump")
			elif p.is_on_wall():
				tap("jump")
		return
	var goal: Vector2
	var near := INF
	var foe: Node = null
	for m: Node in main.room.alive:
		var d: float = (m.position - p.position).length() + absf(m.position.y - p.position.y) * 1.5
		if d < near:
			near = d
			foe = m
	var want: Node = null if foe else shopping(main.room) if main.room.safe and main.room.name != "Camp" and not main.room.lab else trophy(main.room) if main.room.done else null
	if foe:
		goal = foe.center()
	elif want:
		goal = want.position
		if want._near and p.is_on_floor():
			press("right", false)
			press("left", false)
			if t > ready_at.get("buy", 0.0):
				ready_at["buy"] = t + 0.4
				tries[want] = tries.get(want, 0) + 1
				tap("interact")
			return
	elif main.room.done:
		var doors: Array = main.room.get_node("Doors").get_children()
		var door: Node = doors[int(opt.get("문", "0")) % doors.size()]
		goal = door.position
		if door.near():
			press("right", false)
			press("left", false)
			if opt.has("머물기"):
				return
			tap("interact")
			return
	else:
		return
	if goal.y < p.position.y - 190: # 높이 있으면 다음에 올라설 발판부터 고른다
		goal = next_step(main.room, p, goal)
		climbing = true
	else:
		climbing = false
	var dx: float = goal.x - p.position.x
	var dy: float = goal.y - p.position.y
	var far: float = {sword = 100.0, spear = 165.0, hammer = 115.0, staff = 330.0, bow = 430.0, gun = 150.0, glove = 70.0, dagger = 85.0}[game.weapon]
	var reach := far if foe and not climbing else 24.0
	if foe and not climbing and far > 300 and absf(dx) < 150 and p.position.x > 300 and p.position.x < main.room.width() - 300: # 멀리서 쏘는 무기는 거리를 벌린다
		dx = -dx
		reach = 0.0
	if foe and not climbing and absf(dy + 50) >= 120:
		reach = 40.0
	press("right", dx > reach)
	press("left", dx < -reach)
	if dy > 90 and absf(dx) <= reach and foe: # 바로 아래에 있으면 그쪽으로 떨어진다
		press("right", dx > 0)
		press("left", dx <= 0)
	stuck = stuck + delta if absf(p.position.x - last_x) < 1.0 and absf(dx) > reach else 0.0
	last_x = p.position.x
	if game.potions > 0 and game.hp < game.max_hp * 0.55:
		tap("potion")
	if foe and game.bag.size() > 1 and game.swap_wait <= 0.0 and (p.linked() or main.room.time > 60 and int(t) % 20 == 0) and absf(dx) < 260 and absf(dy) < 160:
		tap("swap")
	if foe and not climbing and absf(foe.position.x - p.position.x) < far + 50 and absf(dy + 50) < 130:
		dx = foe.position.x - p.position.x
		if signf(dx) != p.facing and absf(dx) > 10:
			press("right", dx > 0)
			press("left", dx < 0)
		if int(t * 60) % 9 == 0:
			tap("attack")
		if game.skill_wait <= 0.0 and (main.room.alive.size() > 1 or foe.kind.begins_with("boss")):
			tap("skill")
		if foe.mode == 2 and foe.time < 0.6 and randf() < float(opt.get("회피", "0.03")):
			tap("dash")
	elif climbing:
		if stuck > 0.15 and (p.is_on_floor() or p.velocity.y > -60) and absf(dx) > 210:
			tap("jump")
		elif (p.is_on_floor() and absf(dx) < 210) or (p.velocity.y > -60 and not p.is_on_floor() and p.position.y > goal.y - 20):
			if p._air_jumps > 0 or p.is_on_floor():
				tap("jump")
	elif stuck > 0.15 and (p.is_on_floor() or p.velocity.y > -60):
		tap("jump")
	elif dy < -150 and int(t * 60) % 50 == 0 or dy < -150 and p.velocity.y > 100 and randf() < 0.1:
		tap("jump")
	elif foe == null and absf(dx) < 260 and dy < -60 and p.is_on_floor() and int(t * 60) % 30 == 0:
		tap("jump")
	elif dy > 120 and p.is_on_floor() and int(t * 60) % 40 == 0:
		press("down")
		tap("jump")


## 군단장이 남긴 무기. 손이 비었으면 하나 집는다
func trophy(room: Node) -> Node:
	if game.bag.size() < 2:
		for g: Node in room.get_children():
			if "goods" in g and g.goods and g.kind == "weapon" and tries.get(g, 0) < 3:
				return g
	return null


## 상점에서 살 것: 다쳤으면 회복, 남는 돈은 강화. '바꾸기'를 주면 무기도 바꿔 본다
func shopping(room: Node) -> Node:
	for g: Node in room.get_children():
		if not "goods" in g or not g.goods or tries.get(g, 0) >= (3 if g.kind == "upgrade" else 1) or game.coins < g.cost():
			continue
		if g.kind == "heal" and game.potions < game.max_potions() or g.kind == "upgrade" and game.level < 6 or g.kind == "weapon" and opt.has("바꾸기"):
			return g
	return null


func _process(_delta: float) -> bool:
	frames[0] += 1
	frames[1] += int(Engine.time_scale < 0.5)
	if opt.has("폴더") and t >= float(opt.get("부터", "0.6")) + shot * float(opt.get("간격", "0.5")):
		shot += 1
		var path := "%s/%03d.jpg" % [opt["폴더"], shot]
		RenderingServer.frame_post_draw.connect(func() -> void: root.get_texture().get_image().save_jpg(path, 0.9), CONNECT_ONE_SHOT)
	return false


func next_step(room: Node, p: Node, goal: Vector2) -> Vector2:
	if not p.is_on_floor() and aim != Vector2.ZERO:
		return aim
	var row := int(p.position.y / 64)
	var best := INF
	for layer: TileMapLayer in [room.get_node("Platforms"), room.get_node("Ground")]:
		for c: Vector2i in layer.get_used_cells():
			var up := row - c.y
			if up < 2 or up > 5 or c.x < 2 or c.x > room.cells.x - 3 or room.get_node("Ground").get_cell_source_id(c + Vector2i(0, -1)) != -1 or c.y * 64 < goal.y - 40:
				continue
			var at := Vector2(c.x * 64 + 32, c.y * 64)
			var cost := absf(at.x - p.position.x) + 0.6 * absf(at.x - goal.x) + absf(at.y - goal.y) * 0.8
			if cost < best:
				best = cost
				aim = at
	return aim if best < INF else goal
