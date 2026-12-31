class_name Main
extends Node2D
## 게임 전체: 방을 바꾸고, 카메라가 니유를 따라간다.

const ZOOM := 1.2 ## 카메라를 당긴 정도

@export var first_room := "camp"

var room: Room
var tale: Prologue ## 펼쳐져 있는 두루마리
var cut: Control ## 나오고 있는 연출(Shutdown, Waking, Ending). Esc로 건너뛴다
var sealed := false ## 실전 철문이 열리는 연출 전이다
var _focus := Vector2.INF ## 니유 대신 카메라가 비추는 곳
var _lens := 1.0 ## 연출이 카메라를 더 당긴 정도
var _moving := false
var _look := 0.0
var _push := Vector2.ZERO ## 때린 쪽으로 밀린 만큼
var _punch := 0.0 ## 세게 때렸을 때 화면이 당겨진 만큼
@onready var player: Player = $Player
@onready var fx: Fx = $Fx
@onready var hud: Hud = $Screen/Hud
@onready var camera: Camera2D = $Camera
@onready var sky: Background = $Sky/Background
@onready var _lids: ShaderMaterial = $Top/Lids.material


func _enter_tree() -> void:
	Game.main = self


func _ready() -> void:
	player.died.connect(_on_died)
	var pad := CanvasLayer.new() # 휴대폰 조작 단추
	pad.layer = 10
	add_child(pad)
	pad.add_child(Touch.new())
	camera.zoom = Vector2.ONE * ZOOM
	for a in OS.get_cmdline_user_args(): # godot --path game -- 방=lab 처럼 바로 그 방에서 시작
		if a.begins_with("방="):
			first_room = a.get_slice("=", 1)
	if Game.keep and first_room == "camp" and Game.saved.tale and not Game.saved.trained: # 두루마리만 보고 나갔다
		first_room = "training"
	Game.reset_run()
	Game.jump_to(first_room)
	_enter(first_room, "")
	_blink(0.0, 1.0, 0.5)
	if "제목" in OS.get_cmdline_user_args(): # 두루마리의 제목 장부터 본다
		unroll()
		tale.page = tale.pages.size()
		tale._at = float(tale.page)
	elif Game.keep:
		if first_room == "camp" and not Game.saved.tale:
			unroll()
		else:
			_story(first_room, "")


## 배경 이야기가 그려진 두루마리를 펼친다. 처음 켰을 때, 그리고 준비 장소의 두루마리에서
func unroll() -> void:
	if tale or _moving:
		return
	await _scroll()
	Game.saved.tale = true
	Game.store()
	var next := "camp" if Game.saved.trained else "training" # 처음이면 이야기에 이어 몸 쓰는 법을 배운다
	if next == "training":
		Game.move_on(next)
		_enter(next, "")
	await _blink(0.0, 1.0, 0.5)
	player.control = true
	_story(next, "")


## 두루마리를 펼치고 다 볼 때까지 기다린다. 끝나면 눈을 감은 채다. pages를 주면 그 장면만 제목 없이 보여 준다. record까지 주면 끝 글자와 기록으로 맺는다
func _scroll(pages := [], record := []) -> void:
	player.control = false
	player.velocity = Vector2.ZERO
	var layer := CanvasLayer.new()
	layer.layer = 8
	add_child(layer)
	tale = Prologue.new()
	if pages:
		tale.pages = pages
		tale.titled = not record.is_empty()
		tale.record = record
	layer.add_child(tale)
	hud.visible = false
	await tale.finished
	await _blink(1.0, 0.0, 0.3)
	layer.queue_free()
	tale = null
	hud.visible = true


## 연출 하나를 화면 가득 띄운다
func _stage(scene: Control) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 8
	add_child(layer)
	layer.add_child(scene)
	cut = scene
	return layer


## 노멀의 마왕을 쓰러뜨렸다: 시뮬레이션이 꺼지고 유리관에서 깨어난다
func shutdown() -> void:
	if _moving:
		return
	_moving = true
	var first: bool = not Game.saved.cleared
	player.invincible = 9.0
	await get_tree().create_timer(1.15).timeout # 마왕이 터지고 눈구슬이 날아온다
	for p in room.get_children(): # 아직 못 주운 눈구슬까지 챙긴다
		if p is Pickup and p.kind == "eye" and not p.is_queued_for_deletion():
			p._take()
	Game.saved.cleared = true
	Game.store()
	player.control = false
	player.invincible = 0.0
	player.parts.modulate.a = 1.0
	var shot := Image.create(4, 4, false, Image.FORMAT_RGB8)
	if DisplayServer.get_name() != "headless": # 창 없이 돌리는 검사에서는 그림이 나오지 않는다
		await RenderingServer.frame_post_draw
		shot = get_viewport().get_texture().get_image()
	var scene := Shutdown.new()
	var layer := _stage(scene)
	scene.start(ImageTexture.create_from_image(shot), get_viewport().get_canvas_transform() * player.center() / get_viewport_rect().size)
	hud.visible = false
	room.visible = false
	room.theme = "grid"
	room.mood = Color.WHITE
	fx.clear()
	await scene.finished
	cut = null
	create_tween().tween_property(player, "modulate", Color(1.6, 3.0, 3.4, 0.0), 0.5) # 니유도 빛이 되어 꺼진다
	fx.burst(player.center(), Color("8ff6ff"), 26)
	Game.sfx("unload", -6.0, 0.0, 1.5)
	await get_tree().create_timer(0.55).timeout
	await _blink(1.0, 0.0, 0.3)
	layer.queue_free()
	var waking := Waking.new()
	layer = _stage(waking)
	await _blink(0.0, 1.0, 1.1)
	if not waking._over:
		await waking.finished
	cut = null
	await _blink(1.0, 0.0, 0.3)
	layer.queue_free()
	hud.visible = true
	sealed = first
	Game.move_on("camp", "home")
	_enter("camp", "home")
	player.control = false
	await _blink(0.0, 1.0, 0.5)
	_moving = false
	if not first:
		hud.talk(Story.AGAIN)
		return
	hud.talk(Story.REVEAL)
	await hud.told
	await _scroll(Story.TRUTH)
	await _blink(0.0, 1.0, 0.5)
	hud.talk(Story.WARN)
	await hud.told
	await _unseal()


## 실전의 마왕을 처음 쓰러뜨렸다: 눈이 감기고, 아침이 밝고, 두루마리가 이야기를 맺는다. 다시 깼을 때는 finish로 끝난다
func ending(king: King) -> void:
	_moving = true
	player.control = false
	hud.visible = false
	room.done = true
	var scene := Ending.new()
	var layer := _stage(scene)
	Game.sfx("slice", 2.0, 0.0, 0.7)
	Game.sfx("hit_big", 0.0, 0.0, 0.8)
	Game.sfx("boom", -4.0, 0.0, 0.7)
	Game.shake(1.0)
	fx.star(king.center(), 3.4, Color("fff6c8"))
	fx.slit(king.center() + Vector2(-620, 230), king.center() + Vector2(620, -230))
	Game.hitstop(0.75) # 마지막 일격에서 화면이 멈춘다
	_focus = Vector2((king.position.x * 2 + player.position.x) / 3, king.position.y - 150)
	create_tween().tween_property(self, "_lens", 1.3, 1.6).set_trans(Tween.TRANS_SINE)
	await scene.rest(0.5)
	player.invincible = 0.0
	player.velocity.x = 0.0
	player._face(1 if king.position.x > player.position.x else -1)
	for i in 3: # 비틀거린다
		if scene.over:
			break
		king._quake = 0.3
		king._quake_size = 9.0
		fx.burst(king.center() + Vector2(randf_range(-70, 70), randf_range(-60, 60)), Color("ff5a6a"), 8)
		Game.sfx("crunch", -8.0, 0.1, 0.7)
		await scene.rest(0.5)
	if not scene.over:
		await _blink(1.0, 0.0, 0.25)
		scene._t = 0.0
		_blink(0.0, 1.0, 0.3)
		await scene.look()
	for p in room.get_children():
		if p is Pickup:
			p.queue_free()
	add_eyes_of(king)
	if not scene.over:
		_lens = 1.0
		_focus = Vector2(sky.frame_moon((king.position.x + player.position.x) / 2, 640.0 - absf(king.position.x - player.position.x) / 2), king.position.y - 230) # 하늘의 눈이 잘 보이는 자리
		camera.position = _target()
		king.fade_away()
		var morning := create_tween()
		morning.tween_interval(1.1) # 흰 빛이 걷힌 다음에 하늘의 눈이 감긴다
		morning.tween_property(sky, "dawn", 1.0, 5.2).set_trans(Tween.TRANS_SINE)
		await scene.rest(7.6)
	await _blink(1.0, 0.0, 0.4)
	_focus = Vector2.INF
	_lens = 1.0
	cut = null
	layer.queue_free()
	_blink(0.0, 1.0, 0.4)
	await _scroll(Story.FINALE, Game.record())
	Game.saved.hard_cleared = true
	Game.saved.ended = true
	Game.move_on("camp", "home")
	_enter("camp", "home")
	Game.store()
	player.control = false
	await _blink(0.0, 1.0, 0.8)
	_moving = false
	hud.talk(Story.DAWN)


## 터지지 않고 사라지는 마왕의 눈구슬은 바로 챙긴다
func add_eyes_of(king: King) -> void:
	Game.add_eyes(king._eyes())


## 실전 철문의 잠금이 풀리는 것을 보여 준다
func _unseal() -> void:
	player.control = false
	for d: Door in room.get_node("Doors").get_children():
		if d.gate:
			_focus = d.position + Vector2(0, -190)
			create_tween().tween_property(self, "_lens", 1.35, 1.4).set_trans(Tween.TRANS_SINE)
			await get_tree().create_timer(1.5).timeout
			await d.gate.unlock()
			await get_tree().create_timer(0.5).timeout
			hud.title("실전 해금", "바깥으로 나가는 철문이 열렸다")
			await get_tree().create_timer(2.5).timeout
			sealed = false
			d.open()
			_focus = Vector2.INF
			create_tween().tween_property(self, "_lens", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
			await get_tree().create_timer(1.0).timeout
			d.gate.held = false
	player.control = true


## 철문을 지나 진짜 바깥으로 나간다
func depart(door: Door) -> void:
	if _moving:
		return
	player.control = false
	door.gate.held = true
	var side := door.position.x - player.position.x
	player.led = signf(side) * 0.6
	while absf(side) > 8.0 and signf(side) == signf(door.position.x - player.position.x):
		await get_tree().physics_frame
	player.led = 0.0
	player.velocity = Vector2.ZERO
	await player.walk_out()
	door.gate.held = false
	door.gate.shut = true
	await get_tree().create_timer(0.55).timeout
	go(door.target, door.kind)


## 문을 지나 다음 방으로. reward는 그 방을 정리하면 받을 것
func go(id: String, reward: String) -> void:
	if _moving:
		return
	_moving = true
	player.control = false
	player.velocity = Vector2.ZERO
	Game.sfx("gate", -10.0)
	await _blink(1.0, 0.0, 0.28)
	Game.move_on(id, reward)
	_enter(id, reward)
	await get_tree().create_timer(0.12).timeout
	await _blink(0.0, 1.0, 0.36)
	_moving = false
	_story(id, reward)


## 준비 장소와 훈련장에서 들려주는 이야기
func _story(id: String, how: String) -> void:
	if id == "training" and not Game.saved.trained:
		hud.talk(Story.WAKE)
	if id != "camp":
		return
	if how != "home" and not Game.saved.told:
		Game.saved.told = true
		Game.store()
		hud.talk(Story.INTRO)


## 훈련을 마쳤거나 건너뛰었다
func trained() -> void:
	Game.saved.trained = true
	Game.store()


func _enter(id: String, reward: String) -> void:
	if room:
		remove_child(room)
		room.queue_free()
	fx.clear()
	sky.moon = -99
	sky.dawn = float(id == "camp" and Game.saved.ended) # 마왕이 사라진 뒤로 준비 장소는 아침이다
	room = (load("res://rooms/%s.tscn" % id) as PackedScene).instantiate()
	room.reward = reward
	add_child(room)
	move_child(room, 0)
	if sky.dawn > 0.0:
		Villager.gather(room)
	player.arrive()
	player.place(room.get_node("Start").position)
	player.control = true
	_look = 1.0
	camera.position = _target()
	hud.title(room.title, "%d장  %s" % [Game.stage, Game.STAGE[Game.stage]] if Game.step == 0 else "")


## 마지막 보스를 쓰러뜨리고 나가는 문
func finish() -> void:
	player.control = false
	player.velocity = Vector2.ZERO
	hud.win = true
	Game.saved.hard_cleared = true
	Game.store()
	Game.sfx("heal", 0.0)


func _blink(from: float, to: float, seconds: float) -> void:
	var t := create_tween()
	t.tween_method(func(v: float) -> void: _lids.set_shader_parameter("open", v), from, to, seconds).set_trans(Tween.TRANS_SINE)
	await t.finished


func view_center() -> Vector2:
	return camera.position


func _target() -> Vector2:
	var half := get_viewport_rect().size / 2 / ZOOM / _lens
	var at := player.position + Vector2(_look * 110, -150) if _focus == Vector2.INF else _focus
	return Vector2(clampf(at.x, minf(half.x, room.width() / 2), maxf(room.width() - half.x, room.width() / 2)), minf(at.y, room.bottom() - half.y))


func _physics_process(delta: float) -> void:
	_look = lerpf(_look, float(player.facing), 1 - exp(-delta * 2.2))
	var to := _target()
	camera.position.x = lerpf(camera.position.x, to.x, 1 - exp(-delta * (16 if player.rushing() else 7 if _focus == Vector2.INF else 3)))
	camera.position.y = lerpf(camera.position.y, to.y, 1 - exp(-delta * (5 if player.is_on_floor() or to.y > camera.position.y else 2.5)))


func _process(_delta: float) -> void:
	Game.trauma = maxf(0.0, Game.trauma - Game.real_delta * 2.4)
	var k := Game.trauma * Game.trauma * 26
	_push *= exp(-Game.real_delta * 13)
	_punch *= exp(-Game.real_delta * 9)
	camera.offset = _push + Vector2(randf_range(-k, k), randf_range(-k, k))
	camera.zoom = Vector2.ONE * ZOOM * _lens * (1.0 + _punch)


func kick(toward: Vector2, power: float) -> void:
	_push = (_push + toward * 16.0 * power).limit_length(20)
	if power > 0.6:
		_punch = minf(_punch + 0.035 * power, 0.07)


func _on_died() -> void:
	Game.hitstop(0.3)
	await get_tree().create_timer(1.3).timeout
	hud.over = true


func _input(event: InputEvent) -> void:
	if cut:
		if event.is_action_pressed("ui_cancel"):
			cut.skip()
		return
	if tale:
		if event.is_action_pressed("ui_cancel"):
			tale.close()
		elif event.is_action_pressed("attack") or event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
			tale.next()
		return
	if event.is_action_pressed("pause") and not _moving and not hud.over and not hud.win and player.control:
		var layer := CanvasLayer.new()
		layer.layer = 9
		add_child(layer)
		var menu: Control = TouchMenu.new() if Game.touch else KeyMenu.new()
		menu.tree_exited.connect(layer.queue_free)
		layer.add_child(menu)
		get_viewport().set_input_as_handled()
		return
	if hud.talking():
		if event.is_action_pressed("attack") or event.is_action_pressed("interact") or event.is_action_pressed("jump"):
			hud.next_line()
		return
	if (hud.over or hud.win) and event.is_action_pressed("attack"):
		hud.win = false
		if hud.over:
			hud.over = false
			player.revive()
		go("camp", "")
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo and not Game.is_control(event):
		_cheat(event.keycode)


## 편집기에서 실행했을 때만 듣는 시험용 키: [ · ] 앞뒤 무기, F1~F5 처음 다섯 무기 · F6 금화 · F7 몹 정리 · F8 강화 · F9 체력·물약 · F11 눈구슬 · F10 무기 시험장
func _cheat(key: Key) -> void:
	match key:
		KEY_F1, KEY_F2, KEY_F3, KEY_F4, KEY_F5:
			Game.weapon = Weapons.LIST[key - KEY_F1]
			player.equip(Game.weapon)
		KEY_BRACKETLEFT, KEY_BRACKETRIGHT:
			Game.weapon = Weapons.LIST[posmod(Weapons.LIST.find(Game.weapon) + (1 if key == KEY_BRACKETRIGHT else -1), Weapons.LIST.size())]
			player.equip(Game.weapon)
			fx.say(player.center() + Vector2(0, -120), Weapons.DATA[Game.weapon].name, Color("b8f0ff"))
		KEY_F6: Game.add_coins(100)
		KEY_F7:
			for m: Mob in room.alive.duplicate():
				m.hit(9999, Vector2(100, 0), true)
		KEY_F8: Game.level = (Game.level + 1) % (Weapons.MAX_LEVEL + 1)
		KEY_F9:
			Game.potions = Game.max_potions()
			Game.add_hp(999)
		KEY_F11: Game.add_eyes(50)
		KEY_F10:
			if not _moving:
				go("lab", "")
