extends SceneTree
## rig.json과 부위 그림으로 캐릭터 장면을 만든다. 그림이나 동작을 고친 뒤 다시 실행하면 된다.
## godot --headless --path game -s tools/build_unit.gd -- neeyu

var unit_root: Node2D
var skeleton: Skeleton2D
var paths := {} # 뼈 이름 → 장면 기준 경로


func _init() -> void:
	for unit in OS.get_cmdline_user_args():
		if not _build(unit):
			quit(1)
			return
	quit()


func _build(unit: String) -> bool:
	var dir := "res://units/%s" % unit
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/rig.json"))
	var origin := -_v2(data.ground)
	paths.clear()
	unit_root = Node2D.new()
	unit_root.name = unit.to_pascal_case()
	unit_root.set_script(load("res://units/common/unit_rig.gd"))
	unit_root.run_speed = data.run_speed

	skeleton = Skeleton2D.new()
	skeleton.position = origin
	_add(skeleton, "Skeleton2D", unit_root)
	_build_bones(data)

	var parts := Node2D.new()
	parts.set_script(load("res://units/common/fade_group.gd"))
	parts.position = origin
	_add(parts, "Parts", unit_root)
	for part: Dictionary in data.parts:
		_build_part(part, parts, dir)

	var springs := Node.new()
	_add(springs, "Springs", unit_root)
	for s: Dictionary in data.springs:
		_build_spring(s, springs, data)

	var player := AnimationPlayer.new()
	_add(player, "AnimationPlayer", unit_root)
	# 동작을 섞는 동안에도 표정·효과 전환이 빠지지 않게 매 프레임 적용한다
	player.callback_mode_discrete = AnimationMixer.ANIMATION_CALLBACK_MODE_DISCRETE_FORCE_CONTINUOUS
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS # 판정과 그림이 같은 박자로 움직이게
	var events := {}
	var combos := {}
	var count := 0
	for s: Dictionary in data.sets:
		var library := AnimationLibrary.new()
		for a: Dictionary in s.anims:
			library.add_animation(a.id, _build_animation(a))
			events["%s/%s" % [s.id, a.id]] = a.events
			count += 1
		combos[s.id] = PackedStringArray(s.combo)
		player.add_animation_library(s.id, library)
		if not player.has_animation_library(""):
			var base := AnimationLibrary.new()
			base.add_animation("RESET", _build_reset(library))
			player.add_animation_library("", base)
	unit_root.events = events
	unit_root.combos = combos
	unit_root.weapon = &"sword" if combos.has("sword") else StringName(data.sets[0].id)

	var scene := PackedScene.new()
	var error := scene.pack(unit_root)
	if error == OK:
		error = ResourceSaver.save(scene, "%s/%s.tscn" % [dir, unit])
	print("%s: 뼈 %d, 부위 %d, 동작 %d, 결과 %s" % [unit, paths.size(), data.parts.size(), count, error_string(error)])
	unit_root.free()
	return error == OK


func _build_bones(data: Dictionary) -> void:
	var nodes := {}
	var where := {}
	var ends := {}
	for b: Dictionary in data.bones:
		where[b.name] = _v2(b.pos)
	for b: Dictionary in data.bones:
		if b.parent and not ends.has(b.parent):
			ends[b.parent] = where[b.name] - where[b.parent]
	for s: Dictionary in data.springs:
		ends[s.chain[-1]] = _v2(s.tip) - where[s.chain[-1]]
	for b: Dictionary in data.bones:
		var bone := Bone2D.new()
		var parent: Node = nodes[b.parent] if b.parent else skeleton
		bone.position = where[b.name] - (where[b.parent] if b.parent else Vector2.ZERO)
		bone.rest = bone.transform
		bone.set_autocalculate_length_and_angle(false)
		var end: Vector2 = ends.get(b.name, Vector2(0, 40))
		bone.set_length(maxf(end.length(), 8.0))
		bone.set_bone_angle(end.angle())
		_add(bone, b.name, parent)
		nodes[b.name] = bone
		paths[b.name] = unit_root.get_path_to(bone)


func _build_part(part: Dictionary, parent: Node, dir: String) -> void:
	var poly := Polygon2D.new()
	poly.texture = load("%s/parts/%s.png" % [dir, part.name])
	assert(poly.texture, "그림을 찾을 수 없음: " + part.name)
	poly.polygon = _points(part.verts)
	poly.uv = _points(part.uvs)
	var quads := []
	for q: Array in part.quads:
		quads.append(PackedInt32Array(q))
	poly.polygons = quads
	_add(poly, part.name, parent)
	poly.skeleton = poly.get_path_to(skeleton)
	for bone: String in part.weights:
		poly.add_bone(skeleton.get_path_to(unit_root.get_node(paths[bone])), PackedFloat32Array(part.weights[bone]))


func _build_spring(s: Dictionary, parent: Node, data: Dictionary) -> void:
	var chain := SpringChain2D.new()
	_add(chain, String(s.chain[0]).rstrip("0123456789"), parent)
	var list: Array[NodePath] = []
	for bone: String in s.chain:
		list.append(chain.get_path_to(unit_root.get_node(paths[bone])))
	chain.bones = list
	for b: Dictionary in data.bones:
		if b.name == s.chain[-1]:
			chain.tip = _v2(s.tip) - _v2(b.pos)
	chain.stiffness = s.k
	chain.damping = s.d
	chain.max_degrees = s.max


func _build_animation(a: Dictionary) -> Animation:
	var anim := Animation.new()
	anim.length = a.length
	anim.loop_mode = Animation.LOOP_LINEAR if a.loop else Animation.LOOP_NONE
	for t: Dictionary in a.tracks:
		var keys := []
		for k: Array in t.keys:
			keys.append([k[0], k[1] if t.prop == "rotation" else Vector2(k[1], k[2])])
		_track(anim, "%s:%s" % [paths[t.bone], t.prop], keys)
	for part: String in a.vis: # 표정, 무기, 앞뒤 순서가 다른 부위
		_track(anim, "Parts/%s:visible" % part, a.vis[part], true)
	for fx: Array in [["fx_sword", a.fx], ["fx_slash", a.fx], ["fx_slash2", a.fx2]]: # 베기 효과는 서서히 사라진다
		if not unit_root.has_node("Parts/" + fx[0]):
			continue
		var alpha := []
		for span: Array in fx[1]:
			for i in 7:
				alpha.append([lerpf(span[0], span[1], i / 6.0), 1.0 - pow(i / 6.0, 2)])
		_track(anim, "Parts/%s:self_modulate:a" % fx[0], alpha if alpha else [[0.0, 1.0]])
	return anim


## 편집기에서 기본 자세로 되돌릴 때 쓰는 값: 대기 동작의 첫 순간
func _build_reset(library: AnimationLibrary) -> Animation:
	var idle := library.get_animation("idle")
	var reset := Animation.new()
	reset.length = 0.001
	for i in idle.get_track_count():
		var t := reset.add_track(Animation.TYPE_VALUE)
		reset.track_set_path(t, idle.track_get_path(i))
		reset.value_track_set_update_mode(t, idle.value_track_get_update_mode(i))
		reset.track_set_interpolation_type(t, idle.track_get_interpolation_type(i))
		reset.track_insert_key(t, 0.0, idle.track_get_key_value(i, 0))
	return reset


func _track(anim: Animation, path: String, keys: Array, discrete := false) -> void:
	var t := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t, path)
	anim.value_track_set_update_mode(t, Animation.UPDATE_DISCRETE if discrete else Animation.UPDATE_CONTINUOUS)
	anim.track_set_interpolation_loop_wrap(t, false)
	if path.ends_with(":rotation"): # 한 바퀴 돈 팔이 다른 동작으로 넘어갈 때 되감기지 않게
		anim.track_set_interpolation_type(t, Animation.INTERPOLATION_LINEAR_ANGLE)
	for k: Array in keys:
		anim.track_insert_key(t, k[0], k[1])


func _add(node: Node, node_name: String, parent: Node) -> void:
	node.name = node_name
	parent.add_child(node)
	node.owner = unit_root


func _v2(a: Array) -> Vector2:
	return Vector2(a[0], a[1])


func _points(flat: Array) -> PackedVector2Array:
	var list := PackedVector2Array()
	for i in range(0, flat.size(), 2):
		list.append(Vector2(flat[i], flat[i + 1]))
	return list
