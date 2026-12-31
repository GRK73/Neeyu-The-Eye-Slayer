extends RefCounted
## 시험용: 화면에 보이는 예고만 보고 피한다. 사람이 하듯 안전한 자리로 걷고, 낮은 것은 뛰어넘고, 급하면 돌진한다.

## 몸으로 하는 공격 {공격 = [닿는 시각들, 닿는 거리]}
const MELEE := {
	combo = [[0.45, 0.87, 1.34], 250.0], guard = [[1.45], 330.0], chop = [[0.74], 300.0], spin = [[0.5, 0.8, 1.1, 1.4, 1.7], 240.0], leap = [[1.02], 900.0],
	smoke = [[1.3], 260.0], fall_on = [[1.2], 150.0], bite = [[0.6], 420.0], crush = [[1.05], 900.0], inhale = [[3.0], 520.0], thrust = [[0.44, 0.84, 1.25], 400.0], stomp = [[0.62], 280.0], charge = [[0.6, 0.75, 0.9, 1.05], 260.0]}
var held := {}
var notes := []
var _last := 1e9
var _jump_wait := 0


func press(action: String, down: bool) -> void:
	if held.get(action, false) == down:
		return
	held[action] = down
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)


func rest() -> void:
	for a: String in ["left", "right", "jump", "dash"]:
		press(a, false)


## 피할 것이 있어 움직였으면 참
func play(main: Node, p: Node) -> bool:
	press("dash", false)
	_jump_wait -= 1
	if _jump_wait <= 0 and p.is_on_floor():
		press("jump", false)
	var hp: float = main.get_node("/root/Game").hp
	var tree: SceneTree = main.get_tree()
	var go := 0.0
	var busy := false
	var x: float = p.position.x
	var here: Rect2 = p.hurt_rect()
	var stand := Rect2(p.position + Vector2(-20, -105), Vector2(39, 105))
	var calm_down := false # 지금 뛰면 안 된다
	var bad_x := [] # 서 있으면 안 되는 구간 [왼쪽, 오른쪽, 남은 시간]
	for d: Node in tree.get_nodes_in_group("dangers"):
		var left: float = d.wait - d._age
		if left + d.live < 0:
			continue
		busy = true
		if "spots" in d:
			var goal: float = d.spots[0]
			for s: float in d.spots:
				if absf(s - x) < absf(goal - x):
					goal = s
			goal += d.drift * 0.12
			if absf(goal - x) > 22:
				go = signf(goal - x)
				if absf(goal - x) > 318.0 * maxf(left, 0) and left < 0.35 and p.dash_wait <= 0 and absf(goal - x) > 200:
					press("dash", true)
			continue
		if d.damage <= 0 or d._hit:
			continue
		var flat: bool = absf(d.from.y - d.to.y) < 2
		var steep: bool = absf(d.from.x - d.to.x) < 2
		if flat:
			var low: bool = d.from.y + d.wide / 2 > p.position.y - 40 if p.is_on_floor() else d.from.y > main.room.get_node("Start").position.y - 70
			if x < minf(d.from.x, d.to.x) - 40 or x > maxf(d.from.x, d.to.x) + 40:
				continue
			if low:
				if left < _rise(p.position.y - d.from.y + d.wide / 2) and p.is_on_floor():
					press("jump", true)
					_jump_wait = 26
			elif left < 0.75:
				calm_down = true
		elif steep:
			bad_x.append([d.from.x - d.wide / 2 - 34, d.from.x + d.wide / 2 + 34, left])
		elif d.touches(here) and left < 0.06 and p.dash_wait <= 0:
			press("dash", true)
		else: # 비스듬한 칼자국: 몸 높이에서 지나가는 구간
			var u0: float = inverse_lerp(d.from.y, d.to.y, stand.position.y)
			var u1: float = inverse_lerp(d.from.y, d.to.y, stand.end.y)
			var a: float = lerpf(d.from.x, d.to.x, u0)
			var b: float = lerpf(d.from.x, d.to.x, u1)
			var w: float = d.wide / 2 / maxf(0.3, absf(sin((d.to - d.from).angle()))) + 26
			bad_x.append([minf(a, b) - w, maxf(a, b) + w, left])
	for m: Array in _falling(tree):
		bad_x.append(m)
		busy = true
	var bad_now := bad_x.filter(func(r: Array) -> bool: return x > r[0] and x < r[1])
	if not bad_now.is_empty() and go == 0.0:
		var best := x
		var cost := INF
		for i in range(-40, 41):
			var to := x + i * 14.0
			if to < 160 or to > main.room.width() - 160:
				continue
			var c := absf(to - x)
			for r: Array in bad_x:
				if to > r[0] and to < r[1]:
					c += 900.0 / (0.3 + maxf(r[2], 0.0))
			if c < cost:
				cost = c
				best = to
		if absf(best - x) > 6:
			go = signf(best - x)
			var left: float = bad_now.map(func(r: Array) -> float: return r[2]).min()
			if left < 0.05 and p.dash_wait <= 0:
				press("dash", true)
	for s: Node in tree.get_nodes_in_group("shots"):
		if s.back or s.harmless or s.damage <= 0:
			continue
		var away: Vector2 = p.center() - s.position
		if s.kind == "fall" or s.kind == "arrow" and absf(s.velocity.x) < 60:
			continue
		if away.length() > 420 or s.velocity.dot(away) <= 0 and s.kind != "axe":
			continue
		busy = true
		var t := absf(away.x) / maxf(1.0, absf(s.velocity.x))
		var y: float = s.position.y + s.velocity.y * t
		var r: float = s.radius if s.kind != "surge" else s.radius * 0.75
		if y + r < stand.position.y - 4:
			if t < 0.5:
				calm_down = true
		elif y - r < stand.end.y and y - r > stand.end.y - (95 if s.kind != "surge" else 130) and p.is_on_floor() and (t < _rise(stand.end.y - y + r) + (r + 20) / absf(s.velocity.x) or s.kind == "axe" and absf(away.x) < 190) and not calm_down:
			press("jump", true)
			_jump_wait = 26
		elif t < 0.075 and away.length() < 150 and p.dash_wait <= 0:
			press("dash", true)
	for b: Node in tree.get_nodes_in_group("mobs"):
		if not "move" in b or b.mode != b.ATTACK or not MELEE.has(b.move):
			continue
		var gap: float = b.position.x - x
		var spec: Array = MELEE[b.move]
		for at: float in [0.62] if b.move == "leap" and b.kind.begins_with("boss") else spec[0]:
			var left: float = (at - b.time) / b.pace()
			if left < -0.1 or left > (2.6 if b.move == "inhale" else 0.62):
				continue
			busy = true
			if absf(gap) < spec[1] and go == 0.0:
				go = -signf(gap) if b.move != "charge" or left > 0.1 else signf(gap)
				var wall: bool = x < 330 and go < 0 or x > main.room.width() - 330 and go > 0
				if wall:
					go = -go
				if left < 0.07 and absf(gap) < spec[1] and p.dash_wait <= 0:
					press("dash", true)
				elif left < 0.12 and p.dash_wait > 0 and p.is_on_floor() and b.move in ["spin", "charge", "thrust"]:
					press("jump", true)
					_jump_wait = 26
			break
	if calm_down and p.is_on_floor():
		press("jump", false)
	if go and held.get("dash", false):
		p._face(int(go))
	press("right", go > 0)
	press("left", go < 0)
	if hp < _last and _last < 1e8:
		notes.append("x%.0f y%.0f 돌진대기 %.1f %s" % [x, p.position.y, p.dash_wait, tree.get_nodes_in_group("mobs").map(func(m: Node) -> String: return "%s %.2f 거리%.0f" % [m.move if "move" in m else m.kind, m.time, m.position.x - x])])
	_last = hp
	return busy


## 그 높이를 넘으려면 얼마나 일찍 뛰어야 하나
func _rise(high: float) -> float:
	high = minf(high + 8, 200)
	return (980 - sqrt(980 * 980 - 4 * 1175 * high)) / 2350 + 0.035


## 떨어질 자리 표시
func _falling(tree: SceneTree) -> Array:
	var out := []
	for b: Node in tree.get_nodes_in_group("mobs"):
		if "_marks" in b:
			for m: Array in b._marks:
				out.append([m[0] - 62, m[0] + 62, m[1] - 0.1])
	return out
