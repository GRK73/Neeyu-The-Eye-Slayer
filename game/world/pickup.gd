class_name Pickup
extends Node2D
## 주울 수 있는 것: 금화, 눈구슬(영구 재화), 물약, 공격력, 최대 체력, 무기. goods면 진열대에 놓인 것이라 골라서 집는다. 상점 물건은 값을 치러야 한다.

const TEXT := {heal = "물약 +1", power = "공격력 +15%", max = "최대 체력 +20", gold = "금화 +15"}

@export_enum("coin", "eye", "heal", "power", "max", "gold", "upgrade", "weapon") var kind := "coin"
@export var goods := false
@export var gift := "" ## 무기 시험장의 진열대. 이 무기가 값 없이 늘 놓여 있다
var weapon := ""
var grade := 0 ## 무기의 강화 단계
var rivals: Array[Pickup] = [] ## 하나를 고르면 사라질 다른 무기
var _wait := 0.0
@export var price := 0
var velocity := Vector2.ZERO
var _age := 0.0
var _resting := false
var _near := false


## 진열대에 무기를 올린다. 값이 0이면 전에 들던 무기라 그냥 바꿔 들 수 있다
func set_weapon(id: String, cost := -1, level := 0) -> void:
	weapon = id
	grade = level
	price = int(Weapons.DATA[id].price) + level * 12 if cost < 0 else cost
	$Art.texture = Weapons.icon(id, level)
	$Art.scale = Vector2.ONE * 0.8


func cost() -> int:
	return Weapons.upgrade_price(Game.level) if kind == "upgrade" else price


## 가까이 가면 보이는 설명 [이름, 설명…]
func _words() -> Array:
	match kind:
		"weapon":
			var d: Dictionary = Weapons.DATA[weapon]
			var out: String = Game.weapon
			return [d.name + (" +%d" % grade if grade > 0 else ""), d.about, "스킬  %s : %s" % [d.skill, d.skill_about], "교체  %s : %s" % [d.swap, d.swap_about]] + ([] if Game.bag.size() < 2 or gift and Game.has_weapon(gift) else ["%s%s 내려놓는다" % ["지금 든 " + Weapons.DATA[out].name, _object(Weapons.DATA[out].name)]])
		"heal":
			return ["물약  (%d / %d)" % [Game.potions, Game.max_potions()], "체력을 %d 채운다   ·   마시기  %s" % [int(Game.HEAL), Game.key_text("potion")]]
		"upgrade":
			if Game.level >= Weapons.MAX_LEVEL:
				return ["무기 강화 · " + Weapons.DATA[Game.weapon].name, "더는 강해질 수 없다"]
			return ["%s  +%d → +%d" % [Weapons.DATA[Game.weapon].name, Game.level, Game.level + 1], "지금 손에 든 무기의 공격 피해 +20%" + ("   ·   스킬: %s!" % Weapons.STRONG.get(Game.weapon, "더 커진다") if Game.level == 2 else "")]
	return [TEXT[kind]]


## 받침이 있으면 을, 없으면 를
static func _object(word: String) -> String:
	return "을" if (word.unicode_at(word.length() - 1) - 0xAC00) % 28 else "를"


static func drop(what: String, at: Vector2, vel := Vector2(0, -420)) -> void:
	var p := Pickup.new()
	p.kind = what
	p.position = at
	p.velocity = vel
	Game.main.room.add_child.call_deferred(p)


func _ready() -> void:
	z_index = 5
	var art := Sprite2D.new()
	art.name = "Art"
	if kind != "weapon":
		art.texture = load("res://world/art/%s.png" % {gold = "coin", eye = "gem"}.get(kind, kind))
	art.scale = Vector2.ONE * {coin = 0.42, gold = 1.1, eye = 0.62}.get(kind, 0.72)
	add_child(art)
	_resting = goods
	if gift:
		set_weapon(gift, 0)
	if kind == "upgrade":
		art.scale = Vector2.ONE * 0.8


func _physics_process(delta: float) -> void:
	_age += delta
	var player := Game.main.player
	var gap := player.center() - position
	var small := kind in ["coin", "eye"]
	if small and _age > 0.55 and (gap.length() < 260 or Game.main.room.done and _age > 0.9) and Game.hp > 0: # 방을 정리하면 남은 것이 모두 날아온다
		velocity = gap.normalized() * minf(velocity.length() + 2600 * delta, 1100)
		position += velocity * delta
	elif not _resting:
		velocity.y += 1500 * delta
		var next := position + velocity * delta
		var q := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(position, next + velocity.normalized() * 14, 3 if velocity.y > 0 else 1))
		if q:
			velocity = velocity.bounce(q.normal) * 0.42
			_resting = q.normal.y < -0.5 and velocity.length() < 90
		else:
			position = next
	elif not small:
		($Art as Sprite2D).position.y = -16 + 6 * sin(_age * 3)
	_near = gap.length() < (46.0 if small else 80.0)
	if goods:
		if not (Game.main.room.done or Game.main.room.safe): # 싸우는 중에는 집지 못한다
			_near = false
		_wait -= delta
		queue_redraw()
		if _near and _wait <= 0.0 and Input.is_action_just_pressed("interact"):
			_wait = 0.25
			if kind == "upgrade" and Game.level >= Weapons.MAX_LEVEL:
				Game.sfx("clang", -10.0)
			elif kind == "heal" and Game.potions >= Game.max_potions():
				Game.main.fx.say(position + Vector2(0, -90), "물약을 더 들 수 없어요", Color("ff9a9a"))
				Game.sfx("clang", -10.0)
			elif Game.coins < cost():
				Game.main.fx.say(position + Vector2(0, -90), "금화가 모자라요", Color("ff9a9a"))
				Game.sfx("clang", -10.0)
			else:
				Game.add_coins(-cost())
				_take()
	elif _near and _age > 0.35 and Game.hp > 0 and not (kind == "heal" and Game.potions >= Game.max_potions() and Game.hp >= Game.max_hp):
		_take()


func _take() -> void:
	var top := Game.main.player.center() + Vector2(0, -190)
	if kind == "weapon": # 들고 있던 무기는 진열대에 내려놓는다
		if gift and Game.has_weapon(gift): # 시험장: 이미 가진 무기면 그쪽 손으로 바꿔 든다
			if Game.weapon != gift:
				Game.hand = 1 - Game.hand
				Game.main.player.equip(gift)
			return
		var old := Game.take_weapon(weapon, grade)
		Game.main.player.equip(weapon)
		Game.main.fx.star(Game.main.player.center(), 1.1, Color("bff3ff"))
		Game.main.fx.say(top, Weapons.DATA[weapon].name + "!", Color("b8f0ff"))
		Game.sfx("clang", -4.0, 0.02)
		for other in rivals:
			if is_instance_valid(other):
				Game.main.fx.puff(other.position, 0.8)
				other.queue_free()
		rivals.clear()
		if gift:
			return
		if old.is_empty(): # 빈손에 받았다
			queue_free()
		else:
			set_weapon(old.id, 0, old.level)
		return
	if kind == "upgrade":
		Game.level += 1
		Game.main.fx.star(position, 1.2, Color("ffe27a"))
		Game.main.fx.burst(position, Color("ffc83a"), 14)
		Game.main.fx.say(top, "%s +%d" % [Weapons.DATA[Game.weapon].name, Game.level], Color("ffe27a"))
		Game.sfx("clang", 0.0, 0.02)
		Game.sfx("heal", -6.0, 0.02)
		return
	match kind:
		"coin": Game.add_coins(1)
		"eye": Game.add_eyes(1)
		"gold": Game.add_coins(15)
		"heal":
			if Game.potions < Game.max_potions():
				Game.potions += 1
			else: # 더 들 수 없으면 그 자리에서 마신다
				Game.add_hp(Game.HEAL)
		"power": Game.power += 0.15
		"max":
			Game.max_hp += 20
			Game.add_hp(20)
	Game.changed.emit()
	if kind == "coin":
		Game.sfx("coin", -14.0, 0.12)
	elif kind == "eye":
		Game.sfx("gem", -9.0, 0.04)
		Game.main.fx.star(position, 0.4, Color("b98cff"))
	else:
		Game.sfx("heal", -4.0, 0.02)
		Game.main.fx.star(position, 0.8, Color("fff6c8"))
		Game.main.fx.say(Game.main.player.center() + Vector2(0, -90), TEXT[kind], Color("b8ffd0"))
	if goods and kind == "heal": # 상점의 물약은 들 수 있을 만큼 계속 살 수 있다
		return
	queue_free()


func _draw() -> void:
	if not goods:
		return
	var tint := Color("ffe27a") if Game.coins >= cost() else Color("ff9a9a")
	var tag := "금화 %d" % cost() if cost() > 0 else "받기" if Game.bag.size() < 2 else "바꿔 들기"
	if kind == "upgrade" and Game.level >= Weapons.MAX_LEVEL:
		tag = "끝"
	if gift:
		tag = "들고 있음" if Game.weapon == gift else "가방에 있음" if Game.has_weapon(gift) else tag
	if not _near:
		if gift:
			tag = Weapons.DATA[gift].name
		_line(tag, -74, 20 if gift else 24, tint)
		return
	var words := _words()
	var y := -112.0 - (words.size() - 1) * 34
	_line("%s     %s %s" % [words[0], Game.key_text("interact"), tag], y, 28, tint)
	for i in range(1, words.size()):
		_line(words[i], y + 36 * i, 23, Color("e6f4ff"))


func _line(text: String, y: float, px: int, color: Color) -> void:
	var w := Game.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string_outline(Game.font, Vector2(-w / 2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 10, Fx.LINE)
	draw_string(Game.font, Vector2(-w / 2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)
