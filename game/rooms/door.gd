@tool
class_name Door
extends Node2D
## 눈꺼풀 문. 방을 정리하면 눈을 뜬다. 눈동자 색이 다음 방에서 받을 것을 알려 준다.

const LABEL := {gold = "금화", heal = "물약", power = "공격력", max = "최대 체력", shop = "상점", boss = "보스", next = "다음 장으로", end = "빛이 보인다", lab = "무기 시험장", camp = "준비 장소로", home = "낯선 문", training = "훈련장", start = "출격", hard = "실전", elite = "군단장"}
const ICON := {gold = "coin", heal = "heal", power = "power", max = "max"}
const GATE := {boss = "elite", next = "home", end = "home", lab = "power", camp = "home", start = "home", training = "heal"} ## 이름과 다른 그림을 쓰는 문

var kind := "gold"
var target := "camp" ## 이어지는 방. 방에 들어올 때 정해진다(core/game.gd의 next_doors)
var opened := false
var _t := 0.0
var _icon: Texture2D
var _art: Sprite2D
var gate: ExitGate ## 실전으로 나가는 문만 철문이다


func _ready() -> void:
	_art = Sprite2D.new()
	z_index = -1
	_art.texture = load("res://world/art/gate_closed.png")
	_art.scale = Vector2.ONE * 0.72
	_art.position = Vector2(0, -330 * 0.36 + 3)
	add_child(_art)


func set_way(what: String, id: String) -> void:
	kind = what
	target = id
	_icon = load("res://world/art/%s.png" % ICON[kind]) if ICON.has(kind) else null
	if kind == "hard" and gate == null:
		_art.visible = false
		gate = ExitGate.new()
		add_child(gate)


func open() -> void:
	if opened:
		return
	if gate:
		opened = Game.saved.cleared and not Game.main.sealed
		gate.unlocked = opened
		return
	opened = true
	_t = 0.0
	_art.texture = load("res://world/art/gate_%s.png" % GATE.get(kind, kind))
	Game.main.fx.star(position + Vector2(0, -105), 1.3, Color("fff6c8"))
	Game.sfx("gate", -4.0, 0.0)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not opened and gate == null:
		return
	_t += delta
	var k := exp(-_t * 7.0) * cos(_t * 22.0)
	_art.scale = Vector2(1 - 0.12 * k, 1 + 0.12 * k) * 0.72
	queue_redraw()
	if near() and Input.is_action_just_pressed("interact") and Game.main.player.control:
		if kind == "end":
			Game.main.finish()
		elif gate:
			Game.main.depart(self)
		else:
			Game.main.go(target, kind)


func near() -> bool:
	var p := Game.main.player
	return opened and p.is_on_floor() and absf(p.position.x - position.x) < 70 and absf(p.position.y - position.y) < 40


func _draw() -> void:
	if not opened or gate and gate.shut: # 아직 잠긴 철문은 표시등만 켜져 있다
		return
	var y := (-262 if gate == null else -322) + 5 * sin(_t * 2.4)
	var text: String = LABEL[kind]
	if kind == "start" and Game.saved.cleared:
		text = "시뮬레이션"
	if near():
		text = Game.key_text("interact") + "  " + text
	var w := Game.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
	draw_string_outline(Game.font, Vector2(-w / 2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, 10, Fx.LINE)
	draw_string(Game.font, Vector2(-w / 2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("ffe27a") if near() else Color.WHITE)
	if _icon:
		draw_texture_rect(_icon, Rect2(-24, y - 82, 48, 48), false)
