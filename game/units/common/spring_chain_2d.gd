class_name SpringChain2D
extends Node
## 머리카락·망토처럼 몸을 늦게 따라오는 뼈 사슬. 동작이 정한 각도에 흔들림을 덧붙인다.

const STEPS := 4

@export var bones: Array[NodePath]
## 마지막 뼈의 끝점 (뼈 기준 위치)
@export var tip := Vector2(0, 50)
@export var stiffness := 150.0
@export var damping := 13.0
@export_range(0.0, 90.0) var max_degrees := 20.0

var _chain: Array[Bone2D] = []
var _ends: PackedVector2Array
var _pos: PackedVector2Array
var _vel: PackedVector2Array
var _fresh := true
var _base: PackedFloat32Array # 동작이 정한 각도
var _written: PackedFloat32Array # 지난번에 여기서 써넣은 각도


func _ready() -> void:
	process_priority = 10 # AnimationPlayer보다 나중에
	for path in bones:
		_chain.append(get_node(path) as Bone2D)
	for i in _chain.size():
		_ends.append(_chain[i + 1].position if i + 1 < _chain.size() else tip)
	_pos.resize(_chain.size())
	_vel.resize(_chain.size())
	for bone in _chain:
		_base.append(bone.rotation)
		_written.append(bone.rotation)


func _process(delta: float) -> void:
	step(minf(delta, 0.05))


## 흔들림을 멈추고 제자리에서 다시 시작한다.
func snap() -> void:
	_fresh = true


## 유닛 위치를 순간적으로 옮길 때, 흔들림 상태도 같이 옮긴다.
func shift(offset: Vector2) -> void:
	for i in _pos.size():
		_pos[i] += offset


func step(delta: float) -> void:
	var xf := _parent_transform()
	var h := delta / STEPS
	var limit := deg_to_rad(max_degrees)
	for i in _chain.size():
		# 값이 그대로면 동작이 새로 쓰지 않은 것이므로 이전 각도를 유지한다(흔들림이 쌓이지 않게)
		if not is_equal_approx(_chain[i].rotation, _written[i]):
			_base[i] = _chain[i].rotation
		xf = xf * Transform2D(_base[i], _chain[i].position)
		var target := xf * _ends[i]
		if _fresh:
			_pos[i] = target
			_vel[i] = Vector2.ZERO
		var k := stiffness * (1.0 - 0.1 * i)
		for s in STEPS:
			_vel[i] += ((target - _pos[i]) * k - _vel[i] * damping) * h
			_pos[i] += _vel[i] * h
		var angle := clampf((target - xf.origin).angle_to(_pos[i] - xf.origin), -limit, limit)
		_chain[i].rotation = _base[i] + angle
		_written[i] = _chain[i].rotation
		xf = xf * Transform2D(angle, Vector2.ZERO)
	_fresh = false


## 뼈대 기준으로 본 첫 뼈의 부모 위치
func _parent_transform() -> Transform2D:
	var xf := Transform2D.IDENTITY
	var node := _chain[0].get_parent()
	while node is Bone2D:
		xf = (node as Bone2D).transform * xf
		node = node.get_parent()
	return xf
