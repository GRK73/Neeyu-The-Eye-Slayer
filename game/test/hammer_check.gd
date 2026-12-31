extends SceneTree
## 망치: 돌진 거리·피해·무적과, 내려찍은 뒤 언제부터 돌진으로 끊기는지 잰다. godot --headless --path game --fixed-fps 60 -s test/hammer_check.gd
const MOVES := ["attack1", "attack2", "attack3", "skill", "air_slam"]
var game: Node
var main: Node
var p: Node
var t := 0
var n := -6 ## 음수면 무기별 돌진(마지막은 방패를 든 적), 0부터는 끊기
var foe: Node
var x0 := 0.0
var started := 0
var free := 0
var first := 0
var hurt_in := 0
var cancelled := false
var hit_sum := 0.0

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	main = load("res://core/main.tscn").instantiate()
	main.first_room = "shop3"
	root.add_child(main)
	p = main.player

func begin() -> void:
	p.place(Vector2(700, 16 * 64.0))
	p._enter(0)
	p._face(1)
	p.dash_wait = 0.0
	p.invincible = 0.0
	game.skill_wait = 0.0
	foe.position = Vector2(840, 16 * 64.0)
	foe.velocity = Vector2.ZERO
	foe.facing = -1

func call_foe(kind: String) -> void: # 나타나는 동안은 맞지 않으므로 미리 부른다
	main.room.summon(kind, Vector2(1500, 16 * 64.0))
	foe = main.room.alive.back()
	foe.hp = 100000.0
	p.place(Vector2(700, 16 * 64.0))

func end() -> void:
	main.room.alive.erase(foe)
	foe.queue_free()
	t = 0
	n += 1
	first = 0
	cancelled = false
	hurt_in = 0

func _physics_process(_d: float) -> bool:
	if p == null:
		return false
	t += 1
	if t == 1 and n < MOVES.size():
		call_foe("guard" if n == -1 else "basic")
	if t < 70:
		p.invincible = 1.0
	if n < 0:
		if t == 70:
			game.weapon = ["sword", "spear", "hammer", "staff", "bow", "hammer"][n + 6]
			begin()
			x0 = p.position.x
			p._want.dash = 0.1
		if t > 71 and p.state == 2:
			hurt_in += int(p.hurt(1, p.position.x + 50))
			hit_sum = p.position.x - x0
		if t == 110:
			print("%s 돌진: 거리 %.0f, 적이 받은 피해 %.0f, 돌진 중 다침 %d%s" % [game.weapon, hit_sum, 100000.0 - foe.hp, hurt_in, " (방패 든 적)" if n == -1 else ""])
			end()
		return false
	if n >= MOVES.size():
		return true
	if t == 70:
		game.weapon = "hammer"
		begin()
		p._begin(MOVES[n], 0.0)
	if t > 70 and p.state == 1:
		p.dash_wait = 0.0
		p._want.dash = 0.05 if p.rig.time() > p.rig.event("hit_on") * 0.7 else 0.0 # 휘두르기 시작한 뒤로 돌진 키를 계속 누른다
		first = roundi(p.rig.time() * 60)
	elif t > 70 and p.state == 2 and not cancelled:
		cancelled = true
		print("%s: 내려찍기 %d프레임, 돌진으로 끊긴 때 %d프레임, 원래는 %d프레임부터 · 내려찍기 피해 %.0f" % [MOVES[n], roundi(minf(p.rig.events["hammer/" + MOVES[n]].get("thud", 9.0), minf(p.rig.events["hammer/" + MOVES[n]].get("slam", 9.0), p.rig.events["hammer/" + MOVES[n]].get("crash", 9.0))) * 60), first, roundi(p.rig.events["hammer/" + MOVES[n]].cancel * 60 - 6), 100000.0 - foe.hp])
	if t == 200:
		if not cancelled:
			print(MOVES[n], ": 끊기지 않음 ← 잘못")
		end()
	return false
