class_name UnitRig
extends Node2D
## 뼈대로 움직이는 캐릭터의 몸통. 원점은 두 발 사이의 땅, 기본 방향은 왼쪽이다.
## 오른쪽을 보게 하려면 scale.x를 음수로 둔다. 동작은 "무기/동작" 이름으로 들어 있고, weapon만 바꾸면 공격이 통째로 바뀐다.

signal finished(id: StringName)

const HUB := Vector2(742, 744) ## 가까운 손이 쥔 손잡이 가운데(wpn 뼈)
const FAR_HUB := 355.0 ## 먼 손의 x(wpnf 뼈)

@export var run_speed := 900.0 ## 달리기 발과 맞는 이동 속도(원본 크기 기준 px/초)
@export var weapon: StringName = &"sword"
@export var events := {} ## "무기/동작" → {hit_on, hit_off, cancel, …}(초)
@export var combos := {} ## 무기 → 이어지는 공격 이름들

@onready var player: AnimationPlayer = $AnimationPlayer
var current: StringName
var walk := 0.0 ## 0이 아니면 다른 동작을 하면서 다리만 달린다(원본 크기 기준 px/초, 뒷걸음은 음수)
var _walk_time := 0.0
var _walk_rate := 0.0
var _gear: Array[ShaderMaterial] = [] ## 무기 조각에 입힌 겉면
var _slash: ShaderMaterial
var _aura: Sprite2D
var _worn := "" ## 지금 입힌 무기와 단계
var _bare := {} ## 강화하지 않은 무기의 원래 그림 [그림, 자리, 그림 좌표]
var _reach := Rect2() ## 무기가 차지하는 자리(손잡이 가운데가 원점, 앞이 -x)
static var _places := {}
var _legs := {} ## 무기 → [[뼈, 속성, 달리기 동작의 트랙], …]


func _ready() -> void:
	player.animation_finished.connect(func(_id: StringName) -> void: finished.emit(current))
	player.mixer_applied.connect(_walk_legs)
	play(&"idle", 0.0)
	_slash = ShaderMaterial.new()
	_slash.shader = preload("res://units/common/slash.gdshader")


func play(id: StringName, blend := 0.08, speed := 1.0) -> void:
	current = id
	var full := "%s/%s" % [weapon, id]
	if player.current_animation == full:
		player.seek(0.0)
	player.play(full, blend, speed)


## 강화 단계에 맞는 무기 모습으로 갈아입힌다. 그림은 art/neeyu/gear_tiers.py가 만든다
func dress(level: int, glow: Color) -> void:
	for m in _gear:
		m.set_shader_parameter("glow", glow)
	_slash.set_shader_parameter("glow", glow)
	if _aura:
		var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
		_aura.modulate = Color(glow, (0.10 + 0.075 * level) * (0.8 + 0.2 * beat))
	var id := "%s_%d" % [weapon, level]
	if id == _worn:
		return
	_worn = id
	if _places.is_empty():
		_places = JSON.parse_string(FileAccess.get_file_as_string("res://units/neeyu/gear/gear.json"))
	_gear.clear()
	for part: String in {&"bow": ["bowx", "bowdx"], &"glove": ["glovex", "glovef"], &"dagger": ["daggerx", "daggerf"]}.get(weapon, [weapon + "x"]):
		var far := part.ends_with("f") # 먼 손에 쥔 것은 가까운 손의 그림을 옮겨 쓴다
		var art := weapon + "x" if far else part
		var poly: Polygon2D = $Parts.get_node(part)
		if not _bare.has(part):
			_bare[part] = [poly.texture, poly.polygon, poly.uv]
		if level <= 0:
			poly.texture = _bare[part][0]
			poly.polygon = _bare[part][1]
			poly.uv = _bare[part][2]
		else:
			var q: Array = _places[art][level - 1]
			var r := Rect2(q[0] - (HUB.x - FAR_HUB if far else 0.0), q[1], q[2], q[3])
			poly.texture = load("res://units/neeyu/gear/%s_%d.png" % [art, level])
			var s := poly.texture.get_size()
			poly.polygon = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end])
			poly.uv = PackedVector2Array([Vector2.ZERO, Vector2(s.x, 0), Vector2(0, s.y), s])
		if part != "bowdx" and not far:
			_reach = Rect2(poly.polygon[0] - HUB, poly.polygon[3] - poly.polygon[0])
		var skin := ShaderMaterial.new()
		skin.shader = preload("res://units/common/gear.gdshader")
		skin.set_shader_parameter("level", float(level))
		skin.set_shader_parameter("glow", glow)
		poly.use_parent_material = false
		poly.material = skin
		_gear.append(skin)
	var trail: Polygon2D = $Parts/fx_sword
	trail.use_parent_material = false
	trail.material = _slash
	_slash.set_shader_parameter("amount", 1.0 if level > 0 else 0.0)
	_slash.set_shader_parameter("rainbow", 1.0 if level >= 6 else 0.0)
	if not _aura:
		_aura = Sprite2D.new()
		var soft := GradientTexture2D.new()
		soft.gradient = Gradient.new()
		soft.gradient.set_color(0, Color.WHITE)
		soft.gradient.set_color(1, Color(1, 1, 1, 0))
		soft.fill = GradientTexture2D.FILL_RADIAL
		soft.fill_from = Vector2(0.5, 0.5)
		soft.fill_to = Vector2(1.0, 0.5)
		_aura.texture = soft
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_aura.material = add
		find_child("wpn", true, false).add_child(_aura)
	_aura.visible = level > 0
	_aura.position = _reach.get_center()
	_aura.scale = (_reach.size + Vector2(190, 190)) * (1.0 + 0.06 * level) / 64.0


## 무기 위의 한 자리(손잡이에서 [앞으로, 아래로], 원본 크기)가 화면의 어디인가
func spot(at: Vector2) -> Vector2:
	return (find_child("wpn", true, false) as Node2D).to_global(Vector2(-at.x, at.y))


func flash_gear(v: float) -> void:
	for m in _gear:
		m.set_shader_parameter("flash", v)


## 무기 위의 아무 자리(화면 좌표). 반짝이가 뜨는 곳
func gear_point() -> Vector2:
	var at := _reach.position + _reach.size * Vector2(randf_range(0.05, 0.6 if weapon != &"bow" else 0.95), randf_range(0.2, 0.8))
	return (_aura.get_parent() as Node2D).to_global(at)


## 어떤 동작의 한 순간에서 멈춰 서 있는다. pace로 다시 흐르게 한다
func hold(id: StringName, at: float, blend := 0.1) -> void:
	current = id
	player.play("%s/%s" % [weapon, id], blend, 0.001)
	player.seek(at)


## 지금 동작의 빠르기만 바꾼다
func pace(speed: float) -> void:
	player.play(player.current_animation, -1, speed)


func event(what: String, fallback := INF) -> float:
	return events.get("%s/%s" % [weapon, current], {}).get(what, fallback)


func time() -> float:
	return player.current_animation_position if player.is_playing() else INF


func snap_springs() -> void:
	for chain: SpringChain2D in $Springs.get_children():
		chain.snap()


## 동작이 뼈에 적용된 직후, 골반 아래를 달리기 동작으로 바꾼다. 가슴은 골반이 달라진 만큼 되돌려 공격 자세를 지킨다
func _walk_legs() -> void:
	var delta := get_process_delta_time()
	_walk_rate = move_toward(_walk_rate, 1.0 if walk != 0.0 else 0.0, delta * 9.0)
	if _walk_rate <= 0.0:
		return
	var run := player.get_animation("%s/run" % weapon)
	_walk_time = fposmod(_walk_time + delta * walk / run_speed, run.length)
	if not _legs.has(weapon):
		_legs[weapon] = _find_legs(run)
	for l: Array in _legs[weapon]:
		var bone: Node2D = l[0]
		var to: Variant = run.value_track_interpolate(l[2], _walk_time)
		if l[1] == &"rotation":
			var turned := lerp_angle(bone.rotation, to, _walk_rate)
			if l[3]:
				(l[3] as Node2D).rotation -= angle_difference(bone.rotation, turned)
			bone.rotation = turned
		else:
			bone.set(l[1], bone.get(l[1]).lerp(to, _walk_rate))


func _find_legs(run: Animation) -> Array:
	var out := []
	for i in run.get_track_count():
		var path := run.track_get_path(i)
		var id := String(path.get_name(path.get_name_count() - 1)) if path.get_name_count() else ""
		if run.track_get_type(i) != Animation.TYPE_VALUE or not id in ["hip", "u_n", "v_n", "w_n", "u_f", "v_f", "w_f", "p_n", "p_f"]:
			continue
		var bone := player.get_node(player.root_node).get_node(NodePath(path.get_concatenated_names()))
		out.append([bone, path.get_concatenated_subnames(), i, bone.get_node("chest") if id == "hip" else null])
	return out
