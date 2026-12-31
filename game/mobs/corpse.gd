class_name Corpse
extends Sprite2D
## 쓰러진 몹이 맞은 쪽으로 빙글 날아가다 터진다. 이미 죽은 몹이라 아무것도 맞히지 않는다.

var velocity := Vector2.ZERO
var color := Color.WHITE
var _age := 0.0
var _spin := 0.0
const LIFE := 0.34


static func throw(art: Sprite2D, at: Vector2, knock: Vector2, tint: Color) -> void:
	var c := Corpse.new()
	c.texture = art.texture
	c.region_enabled = true
	c.region_rect = art.region_rect
	c.scale = art.scale
	c.material = art.material
	c.position = at
	c.z_index = 6
	c.velocity = Vector2(signf(knock.x) * clampf(absf(knock.x) * 1.7, 380, 900), clampf(knock.y * 1.3, -620, -260))
	c._spin = signf(knock.x) * randf_range(9, 15)
	c.color = tint
	Game.main.room.add_child(c)


static func pop(at: Vector2, knock: Vector2, tint: Color, size := 1.0) -> void:
	var fx := Game.main.fx
	var toward := Vector2(signf(knock.x) * 0.6, -0.8)
	fx.burst(at, tint, 16 if size < 1.3 else 46, toward)
	fx.burst(at, Color.WHITE, 9 if size < 1.3 else 26, toward)


func _physics_process(delta: float) -> void:
	_age += delta
	velocity.y += 1900 * delta
	var next := position + velocity * delta
	var wall := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(position, next + velocity.normalized() * 24, 1))
	if _age > LIFE or wall:
		pop(position, velocity, color)
		Game.main.fx.star(position, 0.7, Color("fff6c8"))
		Game.sfx("pop", -3.0)
		queue_free()
		return
	position = next
	rotation += _spin * delta
	(material as ShaderMaterial).set_shader_parameter("flash", 1.0 - _age / LIFE * 0.7)
