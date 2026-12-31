extends SceneTree
## rooms/maps.gd의 설계도로 타일셋과 방 장면을 만든다.
## godot --headless --path game -s tools/build_rooms.gd
## 만든 장면은 Godot 편집기에서 타일을 칠하거나 몹 자리를 옮겨 고칠 수 있다. 단, 다시 실행하면 설계도대로 덮어쓴다.

const N := 64
const BITS := [TileSet.CELL_NEIGHBOR_TOP_SIDE, TileSet.CELL_NEIGHBOR_RIGHT_SIDE, TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, TileSet.CELL_NEIGHBOR_LEFT_SIDE,
	TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER, TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER, TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER, TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER]
const DIRS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)]

var tiles: Dictionary
var index := {} # 이웃 모양 → 타일 번호
var tile_set: TileSet
var sets := {}
const THEMES := {forest = "", cave = "_cave", castle = "_castle"}


func _initialize() -> void:
	await process_frame # 자동 로드(Game)가 준비된 뒤에 방 스크립트를 읽는다
	tiles = JSON.parse_string(FileAccess.get_file_as_string("res://world/art/tiles.json"))
	for i in tiles.masks.size():
		index[int(tiles.masks[i])] = i
	for theme: String in THEMES:
		_build_tile_set(theme)
	var maps: Dictionary = load("res://rooms/maps.gd").ROOMS
	var bad := 0
	for id: String in maps:
		bad += 0 if _build(id, maps[id]) == OK else 1
	print("방 %d개, 실패 %d개" % [maps.size(), bad])
	quit(bad)


func _build_tile_set(theme: String) -> void:
	tile_set = TileSet.new()
	tile_set.tile_size = Vector2i(N, N)
	tile_set.add_physics_layer()
	tile_set.set_physics_layer_collision_layer(0, 1)
	tile_set.set_physics_layer_collision_mask(0, 0)
	tile_set.add_physics_layer()
	tile_set.set_physics_layer_collision_layer(1, 2)
	tile_set.set_physics_layer_collision_mask(1, 0)
	tile_set.add_terrain_set()
	tile_set.set_terrain_set_mode(0, TileSet.TERRAIN_MODE_MATCH_CORNERS_AND_SIDES)
	tile_set.add_terrain(0)
	tile_set.set_terrain_name(0, 0, "땅")
	tile_set.set_terrain_color(0, 0, Color("6cdbaa"))
	var source := TileSetAtlasSource.new()
	source.texture = load("res://world/art/tiles%s.png" % THEMES[theme])
	source.texture_region_size = Vector2i(N, N)
	tile_set.add_source(source, 0)
	var h := N / 2.0
	for i in int(tiles.tuft[2]) + 1:
		source.create_tile(_at(i))
		var data := source.get_tile_data(_at(i), 0)
		if i <= tiles.eye:
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]))
			data.terrain_set = 0
			data.terrain = 0
			var mask: int = int(tiles.masks[i]) if i < tiles.masks.size() else 255
			for b in 8:
				if mask >> b & 1:
					data.set_terrain_peering_bit(BITS[b], 0)
			if i >= tiles.masks.size():
				data.probability = 0.08
		elif i in Array(tiles.plank).map(func(v: float) -> int: return int(v)):
			data.add_collision_polygon(1)
			data.set_collision_polygon_points(1, 0, PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, -h + 14), Vector2(-h, -h + 14)]))
			data.set_collision_polygon_one_way(1, 0, true)
	var path := "res://world/tiles%s.tres" % THEMES[theme]
	ResourceSaver.save(tile_set, path)
	sets[theme] = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE)


func _at(i: int) -> Vector2i:
	return Vector2i(i % 8, i / 8)


func _build(id: String, m: Dictionary) -> Error:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var theme: String = m.get("theme", "forest")
	tile_set = sets[theme]
	var w: int = m.size[0]
	var h: int = m.size[1]
	var top := [] # 칸마다 땅이 시작되는 줄
	for x in w:
		top.append(h)
	for g: Array in m.ground:
		for x in range(g[0], g[1]):
			top[x] = g[2]
	var solid := {}
	for x in w:
		for y in h:
			if y >= top[x] or x < 2 or x >= w - 2:
				solid[Vector2i(x, y)] = true
	for s: Array in m.get("solid", []):
		for x in range(s[0], s[0] + s[2]):
			for y in range(s[1], s[1] + s[3]):
				solid[Vector2i(x, y)] = true
	var room := Node2D.new()
	room.name = id.to_pascal_case()
	room.set_script(load("res://rooms/room.gd"))
	room.title = m.title
	room.cells = Vector2i(w, h)
	room.safe = m.get("safe", false)
	room.mood = Color(m.get("mood", "ffffff"))
	room.theme = theme
	room.notes = m.get("notes", [])

	var back := Node2D.new()
	back.z_index = -2
	back.modulate = Color(0.66, 0.69, 0.82)
	_add(back, "Back", room, room)
	for p: Array in m.props:
		var art := Sprite2D.new()
		art.texture = load("res://world/art/%s.png" % p[0])
		art.scale = Vector2.ONE * p[2] * (-1 if p[0].begins_with("tree") and rng.randf() < 0.5 else 1)
		art.scale.y = p[2]
		art.position = Vector2(p[1] * N, top[int(p[1])] * N + 4 - art.texture.get_height() * p[2] / 2.0 + (p[3] if p.size() > 3 else 0))
		_add(art, "%s_%d" % [p[0], back.get_child_count()], back, room)

	var layers := {}
	for n: String in ["Grass", "Platforms", "Ground"]:
		var layer := TileMapLayer.new()
		layer.tile_set = tile_set
		_add(layer, n, room, room)
		layers[n] = layer
	for c: Vector2i in solid:
		var mask := 0
		for i in 8:
			var o: Vector2i = c + DIRS[i]
			if solid.has(o) or o.x < 0 or o.x >= w or o.y >= h or (o.y < 0 and solid.has(Vector2i(o.x, 0))):
				mask |= 1 << i
		for pair: Array in [[4, 0, 1], [5, 1, 2], [6, 2, 3], [7, 3, 0]]:
			if not (mask >> pair[1] & 1 and mask >> pair[2] & 1):
				mask &= ~(1 << pair[0])
		var tile: int = index[mask]
		if mask == 255:
			var r := rng.randf()
			tile = int(tiles.eye) if r < 0.035 else int(tiles.stones) if r < 0.12 else tile
		layers.Ground.set_cell(c, 0, _at(tile))
		if not mask & 1 and c.y > 0 and theme != "castle" and rng.randf() < 0.4:
			layers.Grass.set_cell(c + Vector2i(0, -1), 0, _at(int(tiles.tuft[rng.randi() % 3])))
	for p: Array in m.plat:
		for i in int(p[2]):
			var k := 3 if p[2] == 1 else 0 if i == 0 else 2 if i == p[2] - 1 else 1
			layers.Platforms.set_cell(Vector2i(p[0] + i, p[1]), 0, _at(int(tiles.plank[k])))

	var doors := Node2D.new()
	_add(doors, "Doors", room, room)
	for x: float in m.doors:
		var door := Node2D.new()
		door.set_script(load("res://rooms/door.gd"))
		door.position = Vector2(x, top[int(x)]) * N
		_add(door, "Door_%d" % (doors.get_child_count() + 1), doors, room)
	var spawns := Node2D.new()
	_add(spawns, "Spawns", room, room)
	for s: Array in m.mobs:
		var point := Marker2D.new()
		point.set_script(load("res://rooms/spawn_point.gd"))
		point.kind = s[0]
		point.wave = s[2]
		point.position = Vector2(s[1] + 0.5, s[3] if s.size() > 3 else top[s[1]]) * N
		if solid.has(Vector2i(s[1], int(point.position.y / N) - 1)):
			push_error("%s: %s가 땅속에 있다 (%d)" % [id, s[0], s[1]])
			return FAILED
		_add(point, "%s_%d_%d" % [s[0], s[2], spawns.get_child_count()], spawns, room)
	for g: Array in m.get("traps", []): # [종류, x, {줄, 폭, 천장, 왼쪽, 늦춤}]
		var o: Dictionary = g[2] if g.size() > 2 else {}
		var trap := Node2D.new()
		trap.set_script(load("res://world/trap.gd"))
		trap.kind = g[0]
		trap.position = Vector2(g[1], o.get("row", top[int(g[1])])) * N
		trap.wide = o.get("wide", 3)
		trap.up = o.get("up", false)
		trap.left = o.get("left", false)
		trap.delay = o.get("delay", 0.0)
		_add(trap, "Trap_%s_%d" % [g[0], int(g[1])], room, room)
	for spot: Array in [["Start", m.start], ["Reward", m.get("reward", m.start)]]:
		var mark := Marker2D.new()
		mark.position = Vector2(spot[1] + 0.5, top[int(spot[1])]) * N
		_add(mark, spot[0], room, room)
	if m.has("dummy"):
		var dummy := CharacterBody2D.new()
		dummy.set_script(load("res://mobs/mob.gd"))
		dummy.dummy = true
		dummy.position = Vector2(m.dummy + 0.5, top[m.dummy]) * N
		_add(dummy, "Dummy", room, room)
	for d: Array in m.get("dummies", []):
		var dummy := CharacterBody2D.new()
		dummy.set_script(load("res://mobs/mob.gd"))
		dummy.dummy = true
		dummy.kind = d[0]
		dummy.position = Vector2(d[1] + 0.5, d[2] if d.size() > 2 else top[d[1]]) * N
		_add(dummy, "Dummy_%s_%d" % [d[0], d[1]], room, room)
	for g: Array in m.get("gifts", []):
		var table := Sprite2D.new()
		table.texture = load("res://world/art/table.png")
		table.position = Vector2(g[0] + 0.5, top[g[0]]) * N + Vector2(0, -36)
		_add(table, "Table_%d" % back.get_child_count(), back, room)
		var gift := Node2D.new()
		gift.set_script(load("res://world/pickup.gd"))
		gift.kind = "weapon"
		gift.gift = g[1]
		gift.goods = true
		gift.position = table.position + Vector2(0, -52)
		_add(gift, "Gift_%s" % g[1], room, room)
	if m.has("tale"):
		var tale := Node2D.new()
		tale.set_script(load("res://rooms/tale.gd"))
		tale.position = Vector2(m.tale, top[int(m.tale)]) * N
		_add(tale, "Tale", room, room)
	for b: Array in m.get("booths", []):
		var booth := Node2D.new()
		booth.set_script(load("res://rooms/booth.gd"))
		booth.id = b[1]
		booth.position = Vector2(b[0] + 0.5, top[b[0]]) * N
		_add(booth, "Booth_%s" % b[1], room, room)
	if m.has("gates"):
		var training := Node2D.new()
		training.set_script(load("res://rooms/training.gd"))
		var gates: PackedVector2Array = []
		for x: int in m.gates:
			gates.append(Vector2(x + 0.5, top[x]) * N)
		training.gates = gates
		_add(training, "Training", room, room)
	if m.get("lab", false):
		room.lab = true
		var lab := Node2D.new()
		lab.set_script(load("res://rooms/lab.gd"))
		var spots: PackedVector2Array = []
		for x: int in m.live:
			spots.append(Vector2(x + 0.5, top[x]) * N)
		lab.spots = spots
		_add(lab, "Lab", room, room)
	for g: Array in m.get("shop", []):
		var table := Sprite2D.new()
		table.texture = load("res://world/art/table.png")
		table.position = Vector2(g[0] + 0.5, top[g[0]]) * N + Vector2(0, -36)
		_add(table, "Table_%d" % back.get_child_count(), back, room)
		var goods := Node2D.new()
		goods.set_script(load("res://world/pickup.gd"))
		goods.kind = g[1]
		goods.price = g[2]
		goods.goods = true
		goods.position = table.position + Vector2(0, -52)
		_add(goods, "Goods_%s_%d" % [g[1], int(g[0])], room, room)
	var scene := PackedScene.new()
	var error := scene.pack(room)
	if error == OK:
		error = ResourceSaver.save(scene, "res://rooms/%s.tscn" % id)
	room.free()
	return error


func _add(node: Node, node_name: String, parent: Node, owner_root: Node) -> void:
	node.name = node_name
	parent.add_child(node)
	node.owner = owner_root
