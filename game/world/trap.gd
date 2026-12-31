class_name Trap
extends Node2D
## 맵에 놓인 장치. 원점은 바닥에 닿는 자리(매달린 것은 천장에 닿는 자리)다.
## thorns 늘 돋아 있는 속눈썹 가시(up이면 천장에 매달림) · fire 때맞춰 불을 뿜는 눈 석상 · saw 흔들리는 도끼날 · spring 튀어 오르는 방석버섯 · bomb 때리면 터지는 알(적만 다친다)
## 가시·불·도끼날은 적도 다치게 한다.

@export_enum("thorns", "fire", "saw", "spring", "bomb") var kind := "thorns"
@export var wide := 3 ## 가시의 폭(칸), 불이 닿는 길이(칸), 도끼날 줄의 길이(칸)
@export var up := false ## 천장에 매달린다
@export var left := false ## 불을 왼쪽으로 뿜는다
@export var delay := 0.0 ## 때를 어긋나게 한다

const N := 64.0
var _age := 0.0
var _state := 0 ## 0 쉼 · 1 곧 · 2 아픔
var _t := 0.0
var _squash := 0.0
var _hurt := {} ## 적(번호)마다 다시 다칠 때까지


func _ready() -> void:
	z_index = 1
	_age = delay
	if kind == "bomb":
		Game.main.player.struck.connect(_on_struck)
		add_to_group("bombs")


func _on_struck(r: Rect2) -> void:
	if r.intersects(Rect2(position + Vector2(-26, -58), Vector2(52, 58))):
		light()


## 알에 불이 붙는다
func light() -> void:
	if kind == "bomb" and _state == 0:
		_state = 1
		_t = 0.0
		Game.sfx("charge", -8.0, 0.05, 1.4)


## 지금 아픈 자리
func area() -> Rect2:
	match kind:
		"thorns": return Rect2(position + Vector2(-wide * N / 2 + 8, 0 if up else -36), Vector2(wide * N - 16, 36))
		"fire": return Rect2(position + Vector2(-wide * N if left else 0.0, -80), Vector2(wide * N, 56)).grow_individual(-30 if not left else 0, 0, -30 if left else 0, 0)
		"saw": return Rect2(_blade() - Vector2(40, 40), Vector2(80, 80))
	return Rect2()


func _blade() -> Vector2:
	return position + Vector2.from_angle(PI / 2 + minf(1.0, 3.4 / wide) * sin(_age * 2.1)) * wide * N


func _physics_process(delta: float) -> void:
	_age += delta
	_t += delta
	_squash = maxf(0.0, _squash - delta * 3.0)
	var p := Game.main.player
	for id: int in _hurt:
		_hurt[id] -= delta
	match kind:
		"thorns", "saw":
			_state = 2
		"fire":
			var phase := fmod(_age, 3.4)
			var now := 0 if phase < 1.7 else 1 if phase < 2.2 else 2
			if now != _state:
				_go(now)
				var near := absf(p.position.x - position.x) < 900
				if now == 2 and near:
					Game.sfx("dash", -9.0, 0.05, 0.6)
		"spring":
			if absf(p.position.x - position.x) < 50 and p.position.y > position.y - 46 and p.position.y < position.y + 6 and p.velocity.y > 40 and _squash < 0.6:
				p.velocity.y = -1560.0
				p._air_jumps = 1
				p._air_attacks = 1
				p.position.y = position.y - 48
				_squash = 1.0
				Game.sfx("jump", 0.0, 0.04, 0.7)
				Game.main.fx.puff(position + Vector2(0, -30), 0.8)
		"bomb":
			for b: Node2D in get_tree().get_nodes_in_group("bolts"):
				if _state == 0 and b.visible and b.position.distance_to(position + Vector2(0, -34)) < 60:
					light()
			if _state == 1 and _t > 0.45:
				_burst()
				return
	if _state == 2:
		var r := area()
		if r.intersects(p.hurt_rect().grow_individual(-6, 0, -6, 0)):
			p.hurt({thorns = 9, fire = 11, saw = 13}[kind], position.x if kind != "saw" else _blade().x)
		for m: Mob in get_tree().get_nodes_in_group("mobs"):
			if m is Boss or _hurt.get(m.get_instance_id(), 0.0) > 0.0 or not m.can_be_hit() or not r.intersects(m.hurt_rect()):
				continue
			if kind == "thorns" and m.info.has("lift"):
				continue
			_hurt[m.get_instance_id()] = 1.1
			m.hit(16, Vector2(signf(m.position.x - r.get_center().x) * 190, -160), false)
	queue_redraw()


func _go(next: int) -> void:
	_state = next
	_t = 0.0


func _burst() -> void:
	Game.main.fx.boom(position + Vector2(0, -34))
	Game.main.fx.shock(position + Vector2(0, -34), 1.6)
	Game.sfx("boom", -1.0)
	Game.shake(0.6)
	Game.hitstop(0.05)
	for m: Mob in get_tree().get_nodes_in_group("mobs"):
		if m.can_be_hit() and m.center().distance_to(position + Vector2(0, -34)) < 210:
			m.hit(55 * Game.mob_hp(), Vector2(signf(m.position.x - position.x + 0.1) * 460, -380), true)
	for b: Trap in get_tree().get_nodes_in_group("bombs"): # 가까운 알도 이어서 터진다
		if b != self and b.position.distance_to(position) < 210:
			b.light()
	queue_free()


func _spike(base: Vector2, tip: Vector2, w: float, dark: Color, pale: Color) -> void:
	var n := (tip - base).normalized().orthogonal() * w
	draw_colored_polygon(PackedVector2Array([base + n * 1.45, base - n * 1.45, tip + (tip - base).normalized() * 7]), Fx.LINE)
	draw_colored_polygon(PackedVector2Array([base + n, base - n, tip]), dark)
	draw_colored_polygon(PackedVector2Array([base + n * 0.85, base + n * 0.1, tip]), pale)


func _draw() -> void:
	match kind:
		"thorns": # 휘어진 속눈썹 모양
			var s := 1.0 if up else -1.0
			for i in wide * 3:
				var x := (i + 0.5) * N / 3 - wide * N / 2
				_spike(Vector2(x, -4 * s), Vector2(x + 7 * sin(i * 2.3), s * (30 + 12 * absf(sin(i * 1.7)))), 6.5, Color("a01c46"), Color("ff6a8a"))
		"fire":
			var d := -1.0 if left else 1.0
			if _state == 2:
				for i in 13:
					var u := fmod(_t * 1.9 + i / 13.0, 1.0)
					var at := Vector2(d * (26 + u * (wide * N - 40)), -52 + 13 * sin(i * 2.4 + _t * 14) * u)
					var r := (12 + 25 * u) * (1.0 - u * u * 0.55) * minf(1.0, _t * 8)
					draw_circle(at, r + 5, Color(Fx.LINE, 0.85))
				for i in 13:
					var u := fmod(_t * 1.9 + i / 13.0, 1.0)
					var at := Vector2(d * (26 + u * (wide * N - 40)), -52 + 13 * sin(i * 2.4 + _t * 14) * u)
					var r := (12 + 25 * u) * (1.0 - u * u * 0.55) * minf(1.0, _t * 8)
					draw_circle(at, r, Color("ffe45c").lerp(Color("ff4a2a"), u))
					draw_circle(at, r * 0.5, Color("fff6c8").lerp(Color("ffb020"), u))
			draw_rect(Rect2(-34, -14, 68, 14), Fx.LINE)
			draw_rect(Rect2(-29, -11, 58, 9), Color("6a5a88"))
			draw_circle(Vector2(0, -50), 41, Fx.LINE)
			draw_circle(Vector2(0, -50), 35, Color("8a7aa8"))
			draw_circle(Vector2(d * 9, -50), 25, Fx.LINE)
			draw_circle(Vector2(d * 9, -50), 20, Color("fff2e4"))
			draw_circle(Vector2(d * 15, -50), 12, Color("ff8a2a") if _state == 0 else Color("ffe14a"))
			draw_circle(Vector2(d * 17, -50), 5 if _state == 0 else 3, Fx.LINE)
			if _state == 1:
				draw_arc(Vector2(d * 12, -50), 28 - 30 * _t, 0, TAU, 24, Color(1, 0.85, 0.3, 0.9), 5)
			else:
				draw_line(Vector2(-26, -74), Vector2(26, -78), Fx.LINE, 10)
		"saw":
			var at := _blade() - position
			var way := at.normalized()
			var n := way.orthogonal()
			draw_line(Vector2.ZERO, at, Fx.LINE, 13)
			draw_line(Vector2.ZERO, at, Color("8a7aa8"), 6)
			draw_circle(Vector2.ZERO, 13, Fx.LINE)
			for layer: Array in [[1.0, Fx.LINE], [0.87, Color("c9d3e4")]]:
				var pts: PackedVector2Array = []
				for i in 13:
					var a := lerpf(-1.25, 1.25, i / 12.0)
					pts.append(at + (way * cos(a) + n * sin(a)) * 50 * layer[0])
				pts.append(at - way * 26 * layer[0] + n * 14)
				pts.append(at - way * 26 * layer[0] - n * 14)
				draw_colored_polygon(pts, layer[1])
			draw_circle(at, 16, Fx.LINE)
			draw_circle(at, 12, Color("fff2e4"))
			draw_circle(at + way * 3, 6, Color("ff3a4a"))
		"spring":
			var k := _squash * sin(_squash * 16)
			draw_set_transform(Vector2.ZERO, 0, Vector2(1 + 0.25 * k, 1 - 0.4 * k))
			draw_colored_polygon(PackedVector2Array([Vector2(-20, 0), Vector2(20, 0), Vector2(14, -28), Vector2(-14, -28)]), Fx.LINE)
			draw_colored_polygon(PackedVector2Array([Vector2(-14, -3), Vector2(14, -3), Vector2(9, -26), Vector2(-9, -26)]), Color("ffe4c8"))
			for layer: Array in [[56.0, 30.0, Fx.LINE], [50.0, 24.0, Color("ff7ab8")]]:
				var cap: PackedVector2Array = []
				for i in 17:
					var a := PI + PI * i / 16
					cap.append(Vector2(cos(a) * layer[0], -24 + sin(a) * layer[1]))
				cap.append(Vector2(layer[0] - 8, -14 if layer[0] > 52 else -19))
				cap.append(Vector2(-layer[0] + 8, -14 if layer[0] > 52 else -19))
				draw_colored_polygon(cap, layer[2])
			for x: float in [-26, 4, 30]:
				draw_circle(Vector2(x, -36 + absf(x) * 0.2), 6, Color("fff2f8"))
			draw_set_transform(Vector2.ZERO)
		"bomb":
			var beat := 1.0 + (0.12 * sin(_t * 60) if _state == 1 else 0.03 * sin(_age * 4))
			draw_set_transform(Vector2(0, -30), 0.08 * sin(_age * 3), Vector2(beat, beat * 1.12))
			draw_circle(Vector2.ZERO, 31, Fx.LINE)
			draw_circle(Vector2.ZERO, 26, Color("ff9a3a") if _state == 0 or fmod(_t, 0.1) < 0.05 else Color("fff6c8"))
			draw_circle(Vector2(-8, -9), 8, Color("ffd9a0"))
			draw_circle(Vector2(2, 3), 12, Fx.LINE)
			draw_circle(Vector2(2, 3), 8.5, Color("fff2e4"))
			draw_circle(Vector2(2, 3), 4, Color("c4183c"))
			draw_set_transform(Vector2.ZERO)
