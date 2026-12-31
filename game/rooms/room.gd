class_name Room
extends Node2D
## 방 하나. 무리를 모두 쓰러뜨리면 보상이 나오고 문이 열린다.

signal cleared

@export var title := ""
@export var cells := Vector2i(46, 20)
@export var safe := false ## 싸움이 없는 방
@export var lab := false ## 무기 시험장
@export var mood := Color.WHITE ## 배경에 입히는 색
@export_enum("forest", "cave", "castle", "grid") var theme := "forest" ## 배경과 타일의 종류
@export var notes: Array = [] ## 허공에 적는 안내 글 [[x, y, 글], …]

var reward := ""
var held := false ## 훈련이 끝날 때까지 문을 열지 않는다(rooms/training.gd)
var time := 0.0 ## 싸운 시간
var wave := 0
var last_wave := 0
var done := false
var alive: Array[Mob] = []
var _wait := 0.9
var _count := 0 ## 나온 잡몹의 수
const VARIANT := 4 ## 실전에서는 이만큼마다 한 마리가 변종이다


func _ready() -> void:
	for s: SpawnPoint in $Spawns.get_children():
		last_wave = maxi(last_wave, s.wave)
		if s.kind == "captain": # 이번 판에 아직 만나지 않은 군단장
			s.kind = Game.next_captain()
		Mob.warm(s.kind)
	var ways := [["camp", "camp"]] if lab or held else Game.next_doors()
	var doors := $Doors.get_children()
	for i in doors.size():
		if i < ways.size():
			doors[i].set_way(ways[i][0], ways[i][1])
		else:
			$Doors.remove_child(doors[i])
			doors[i].queue_free()
	var stock := Weapons.LIST.filter(func(id: String) -> bool: return not Game.has_weapon(id))
	stock.shuffle()
	for p in get_children():
		if p is Pickup and p.kind == "weapon" and not p.gift:
			p.set_weapon(stock.pop_back(), -1, Game.stage - 1)


func width() -> float:
	return cells.x * 64.0


func bottom() -> float:
	return cells.y * 64.0


## 발밑과 그 양옆이 모두 땅인가. 구덩이 끝에 걸친 자리나 뛰어올라 선 발판은 아니다
func firm(at: Vector2) -> bool:
	for x: float in [-72.0, 0.0, 72.0]:
		var q := PhysicsRayQueryParameters2D.create(at + Vector2(x, -12), at + Vector2(x, 14), 1)
		if get_world_2d().direct_space_state.intersect_ray(q).is_empty():
			return false
	return true


func _physics_process(delta: float) -> void:
	if done or held:
		return
	if Game.hp > 0:
		time += delta
	_wait -= delta
	if _wait > 0.0 or not alive.is_empty():
		return
	if safe or wave >= last_wave:
		_clear()
	else:
		wave += 1
		_wait = 0.3
		for s: SpawnPoint in $Spawns.get_children():
			if s.wave == wave:
				_spawn(s)


func _spawn(s: SpawnPoint) -> void:
	_count += 1
	summon(s.kind, s.position, Mob.TRAITS.keys().pick_random() if Game.hard and _count % VARIANT == 0 else "")


func summon(kind: String, at: Vector2, variant := "") -> void:
	var m: Mob = Boss.make(kind) if Boss.BOSSES.has(kind) else Mob.new()
	m.kind = kind
	m.position = at
	if not m is Boss:
		m.trait_id = variant
	m.facing = -1 if Game.main.player.position.x < at.x else 1
	m.gone.connect(func(who: Mob) -> void:
		alive.erase(who)
		if alive.is_empty() and wave >= last_wave and not safe: # 방의 마지막 한 마리
			Game.slow(0.9 if who is Boss else 0.4, 0.25)
			Game.kick(Vector2(0, -1), 1.0)
		_wait = 0.7)
	alive.append(m)
	add_child(m)
	Game.main.fx.puff(at, 1.1)


func _clear() -> void:
	done = true
	if name == "Boss3" and not Game.hard and Game.hp > 0: # 노멀의 마왕은 시뮬레이션이었다
		Game.main.shutdown()
		return
	for d: Door in $Doors.get_children():
		d.open()
	if not safe:
		var at: Vector2 = $Reward.position + Vector2(0, -150)
		Game.main.fx.star(at, 1.2, Color("fff6c8"))
		for what in (["max", "power", "heal", "gold", "gold"] if reward == "boss" else [reward if Pickup.TEXT.has(reward) else "gold"]):
			if Pickup.TEXT.has(what):
				Pickup.drop(what, at + Vector2(randf_range(-30, 30), 0), Vector2(randf_range(-190, 190) if reward == "boss" else 0.0, -300))
		for i in 12 + 4 * Game.stage: # 방을 정리한 값
			Pickup.drop("coin", at, Vector2(randf_range(-260, 260), randf_range(-620, -260)))
		if name.begins_with("Elite"):
			_trophies()
	cleared.emit()


## 군단장이 남긴 무기 둘. 하나만 고를 수 있다
func _trophies() -> void:
	var stock := Weapons.LIST.filter(func(id: String) -> bool: return not Game.has_weapon(id))
	stock.shuffle()
	var pair: Array[Pickup] = []
	for side: float in [-1, 1]:
		var table := Sprite2D.new()
		table.texture = load("res://world/art/table.png")
		table.position = $Reward.position + Vector2(side * 150, -36)
		table.z_index = -1
		add_child(table)
		var one := Pickup.new()
		one.kind = "weapon"
		one.goods = true
		one.position = table.position + Vector2(0, -52)
		add_child(one)
		one.set_weapon(stock.pop_back(), 0, Game.stage - 1 + int(randf() < 0.35))
		pair.append(one)
		Game.main.fx.star(one.position, 1.2, Color("bff3ff"))
	pair[0].rivals = [pair[1]]
	pair[1].rivals = [pair[0]]


func _draw() -> void:
	for n: Array in notes:
		var lines: PackedStringArray = (String(n[2]) if Engine.is_editor_hint() else Game.keyed(n[2])).split("\n")
		for i in lines.size():
			var w := Game.font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
			var at := Vector2(n[0] * 64.0 - w / 2, n[1] * 64.0 + i * 36)
			draw_string_outline(Game.font, at, lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 26, 9, Color(Fx.LINE, 0.8))
			draw_string(Game.font, at, lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("e6f4ff"))
