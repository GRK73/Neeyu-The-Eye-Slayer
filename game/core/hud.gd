class_name Hud
extends Control
## 체력·금화·무기와 스킬·지금 몇 번째 방인지·보스 체력·방 이름.

signal told ## 대화가 끝났다

var _shown_hp := 100.0
var _title := ""
var _title_t := 9.0
var _portrait: Texture2D
var _icon := {}
var over := false ## 쓰러짐 화면
var win := false ## 끝까지 깬 화면
var _under := ""
var _lines: Array = [] ## 대화 [[누가, 말], …]
var _line := 0
var _typed := 0.0
var _after := Callable()
var _ready_glow := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	for n in ["portrait_ring", "coin", "power", "heal", "gem"]:
		_icon[n] = load("res://world/art/%s.png" % n)
	for id: String in Weapons.LIST:
		_icon[id] = load("res://player/art/w_%s.png" % id)
	if ResourceLoader.exists("res://core/portrait.png"):
		_portrait = load("res://core/portrait.png")


func title(text: String, under := "") -> void:
	_title = text
	_under = under
	_title_t = 0.0


## 대화창을 띄운다. 끝나면 then을 부른다
func talk(lines: Array, then := Callable()) -> void:
	_lines = lines
	_line = 0
	_typed = 0.0
	_after = then
	Game.main.player.control = false
	Game.main.player.velocity.x = 0.0


func talking() -> bool:
	return not _lines.is_empty()


## 공격 키로 넘긴다. 글자가 다 나오기 전이면 한꺼번에 보여 준다
func next_line() -> void:
	if _typed < String(_lines[_line][1]).length():
		_typed = 999.0
		return
	Game.sfx("coin", -16.0)
	_line += 1
	_typed = 0.0
	if _line >= _lines.size():
		_lines = []
		Game.main.player.control = true
		if _after.is_valid():
			_after.call()
		told.emit()


func _process(delta: float) -> void:
	_title_t += delta
	_typed += delta * 34.0
	_ready_glow = maxf(0.0, _ready_glow - delta * 2.5) if Game.skill_wait <= 0.0 else 1.0
	_shown_hp = move_toward(_shown_hp, Game.hp, delta * maxf(20, absf(_shown_hp - Game.hp) * 3))
	queue_redraw()


func _text(at: Vector2, text: String, px: int, color := Color.WHITE, align := 0.0) -> void:
	var w := Game.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string_outline(Game.font, at - Vector2(w * align, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(px * 0.36), Color(Fx.LINE, color.a))
	draw_string(Game.font, at - Vector2(w * align, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)


func _bar(r: Rect2, rate: float, lag: float, color: Color) -> void:
	draw_rect(r.grow(6), Fx.LINE)
	draw_rect(r, Color("4a3558"))
	draw_rect(Rect2(r.position, Vector2(r.size.x * lag, r.size.y)), Color("ffe9d0"))
	draw_rect(Rect2(r.position, Vector2(r.size.x * rate, r.size.y)), color)
	draw_rect(Rect2(r.position, Vector2(r.size.x * rate, r.size.y * 0.32)), Color(1, 1, 1, 0.28))


func _draw() -> void:
	var low := size.y - 40 if not Game.touch else 268.0 if Game.step >= 0 else 150.0 # 휴대폰에서는 단추 자리를 비우려고 위로 올린다
	draw_set_transform(Vector2(Touch.inset if Game.touch else 0.0, 0))
	var rate := Game.hp / Game.max_hp
	var danger := rate < 0.3 and Game.hp > 0
	_bar(Rect2(176, low - 52, 340 * Game.max_hp / 100.0, 26), rate, _shown_hp / Game.max_hp, Color("ff3d5a") if not danger else Color("ff3d5a").lerp(Color.WHITE, 0.25 + 0.25 * sin(Time.get_ticks_msec() * 0.012)))
	_text(Vector2(186, low - 31), "%d / %d" % [ceili(Game.hp), int(Game.max_hp)], 22)
	draw_texture_rect(_icon.portrait_ring, Rect2(28, low - 128, 136, 136), false)
	if _portrait:
		draw_texture_rect(_portrait, Rect2(38, low - 126, 116, 116), false)
	draw_texture_rect(_icon.coin, Rect2(176, low - 14, 36, 36), false)
	_text(Vector2(220, low + 14), str(Game.coins), 26, Color("ffe27a"))
	draw_texture_rect(_icon.gem, Rect2(286, low - 15, 38, 38), false)
	_text(Vector2(330, low + 14), str(int(Game.saved.eyes)), 26, Color("d9b8ff"))
	for i in Game.max_potions(): # 물약
		draw_texture_rect(_icon.heal, Rect2(176 + i * 40, low - 104, 38, 42), false, Color.WHITE if i < Game.potions else Color(0.16, 0.1, 0.24, 0.6))
	_text(Vector2(184 + Game.max_potions() * 40, low - 74), "" if Game.touch else Game.key_text("potion"), 22, Color("7dffa8") if Game.potions > 0 else Color("9aa4c4"))
	if Game.power > 1.001:
		draw_texture_rect(_icon.power, Rect2(410, low - 16, 38, 38), false)
		_text(Vector2(454, low + 14), "+%d%%" % roundi((Game.power - 1) * 100), 24, Color("ffb0c0"))
	var room := Game.main.room
	if Game.step >= 0 and room:
		_road()
	draw_set_transform(Vector2.ZERO)
	if not Game.touch:
		_weapon()
	if room == null:
		return
	var end := size.x - 40 - (120.0 + Touch.inset if Game.touch else 0.0)
	if not room.safe and not room.done:
		for m in room.alive:
			if m is Boss:
				_bar(Rect2(size.x / 2 - 380, 74, 760, 22), maxf(m.hp, 0) / m.info.hp, maxf(m.hp, 0) / m.info.hp, Color("ff4a5a") if m.rage else Color("b03ae0"))
				for i in m.lives: # 남은 페이즈
					draw_circle(Vector2(size.x / 2 + 404 + i * 26, 85), 12, Fx.LINE)
					draw_circle(Vector2(size.x / 2 + 404 + i * 26, 85), 8, Color("ff4a5a"))
				_text(Vector2(size.x / 2, 58), m.info.name, 32, Color.WHITE, 0.5)
		if room.last_wave > 1:
			_text(Vector2(end, 60), "무리 %d / %d   남은 눈까리 %d" % [room.wave, room.last_wave, room.alive.size()], 26, Color("e6f4ff"), 1.0)
	elif room.done and not room.safe and room.get_node("Doors").get_child(0).opened:
		_text(Vector2(end, 60), "문이 눈을 떴다", 26, Color("ffe27a"), 1.0)
	if room.safe and not room.lab and Game.step < 0 and not talking() and not Game.touch:
		_text(Vector2(size.x - 40, 60), "Esc  멈춤 · 키 설정" + (" · 훈련 건너뛰기" if room.held else ""), 26, Color("cfe0ff"), 1.0)
	if _title_t < 2.6:
		var a := minf(minf(_title_t * 3, 1), (2.6 - _title_t) * 2)
		_text(Vector2(size.x / 2, size.y * 0.27), _title, 64, Color(1, 1, 1, a), 0.5)
		if _under:
			_text(Vector2(size.x / 2, size.y * 0.27 - 78), _under, 34, Color(1, 0.89, 0.48, a), 0.5)
	if win: # 실전을 다시 깼을 때. 처음에는 엔딩(story/ending.gd)이 나온다
		var box := Rect2(size / 2 - Vector2(500, 250), Vector2(1000, 430))
		draw_rect(box.grow(7), Fx.LINE)
		draw_rect(box, Color("21173a"))
		draw_rect(Rect2(box.position, Vector2(box.size.x, 7)), Color("ffd23a"))
		_text(box.position + Vector2(500, 98), "다시 한 번, 마왕의 눈을 감겼다", 58, Color("ffe9a8"), 0.5)
		var rows := Game.record()
		for i in rows.size():
			_text(box.position + Vector2(400, 178 + i * 56), rows[i][0], 28, Color("b9a8e0"), 1.0)
			_text(box.position + Vector2(440, 180 + i * 56), rows[i][1], 34)
		_text(box.position + Vector2(500, 392), ("화면을 두드려" if Game.touch else Game.key_text("attack")) + "   준비 장소로", 28, Color("cfe0ff"), 0.5)
	if over:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.03, 0.1, 0.62))
		var known: bool = Game.saved.cleared and not Game.hard
		_text(size / 2 + Vector2(0, -50), "시뮬레이션 종료" if known else "기체 파괴", 76, Color("ffd0d8"), 0.5)
		_text(size / 2 + Vector2(0, 14), "전투 기록을 저장했다" if known else "기억과 경험을 새 기체로 옮기고 있다…", 34, Color("d9b8ff"), 0.5)
		_text(size / 2 + Vector2(0, 74), "쓰러뜨린 눈까리 %d   ·   모은 눈구슬 %d   ·   %s  준비 장소로" % [Game.kills, Game.gems, "두드려서" if Game.touch else Game.key_text("attack")], 30, Color.WHITE, 0.5)
	if talking():
		_talk()


func _talk() -> void:
	var box := Rect2(size.x / 2 - 620, size.y - 330, 1240, 190)
	draw_rect(box.grow(6), Fx.LINE)
	draw_rect(box, Color(0.13, 0.09, 0.22, 0.96))
	draw_rect(Rect2(box.position, Vector2(box.size.x, 6)), Color("8ff0ff"))
	_text(box.position + Vector2(36, 48), _lines[_line][0], 30, Color("8ff0ff"))
	var text := String(_lines[_line][1]).left(int(_typed))
	var rows := text.split("\n")
	for i in rows.size():
		_text(box.position + Vector2(36, 100 + i * 42), rows[i], 30)
	if _typed > String(_lines[_line][1]).length():
		_text(box.end + Vector2(-30, -20), ("" if Game.touch else Game.key_text("attack")) + " ▶", 24, Color(1, 1, 1, 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.006)), 1.0)


## 오른쪽 아래: 든 무기와 강화 단계, 스킬이 다시 차는 정도
func _weapon() -> void:
	var at := Vector2(size.x - 112, size.y - 112)
	var info: Dictionary = Weapons.DATA[Game.weapon]
	draw_circle(at, 74, Fx.LINE)
	draw_circle(at, 66, Color("3a2c5c"))
	draw_circle(at, 58, Color(Weapons.glow(), 0.1 * Game.level * (0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.005))) if Game.level > 0 else Color.TRANSPARENT)
	draw_texture_rect(Weapons.icon(Game.weapon, Game.level), Rect2(at - Vector2(54, 54), Vector2(108, 108)), false)
	var wait: float = clampf(Game.skill_wait / info.cool, 0, 1)
	if wait > 0.0:
		var pie := PackedVector2Array([at])
		for i in 33:
			pie.append(at + Vector2.from_angle(-PI / 2 - TAU * wait * i / 32) * 66)
		draw_colored_polygon(pie, Color(0.06, 0.02, 0.12, 0.66))
		_text(at + Vector2(0, 14), "%.1f" % Game.skill_wait, 34, Color.WHITE, 0.5)
	draw_arc(at, 66, -PI / 2, -PI / 2 + TAU * (1 - wait), 48, Color("8ff0ff") if wait <= 0 else Color("6a7ab0"), 6 + 8 * _ready_glow * float(wait <= 0))
	if Game.level > 0:
		_text(at + Vector2(48, -44), "+%d" % Game.level, 32, Weapons.glow().lerp(Color.WHITE, 0.25), 0.5)
	for i in int(info.get("clip", 0)): # 눈총에 남은 발
		var spot := at + Vector2(-100 - i * 30, -30)
		draw_circle(spot, 12, Fx.LINE)
		draw_circle(spot, 8.5, Color("ffd23a") if i < Game.main.player.ammo else Color("4a4066"))
	_text(at + Vector2(-88, 20), info.name, 24, Color.WHITE, 1.0)
	if Game.bag.size() > 1: # 다른 손의 무기. 테두리가 다 차면 바꿔 들 수 있다
		var other: Dictionary = Game.bag[1 - Game.hand]
		var spot := at + Vector2(38, -128)
		var left: float = clampf(Game.swap_wait / Game.SWAP_COOL, 0, 1)
		draw_circle(spot, 46, Fx.LINE)
		draw_circle(spot, 40, Color("3a2c5c"))
		draw_texture_rect(Weapons.icon(other.id, other.level), Rect2(spot - Vector2(33, 33), Vector2(66, 66)), false, Color.WHITE if left <= 0 else Color(0.55, 0.5, 0.7))
		draw_arc(spot, 40, -PI / 2, -PI / 2 + TAU * (1 - left), 40, Color("ffd23a") if left <= 0 else Color("6a7ab0"), 5)
		if left > 0.0:
			_text(spot + Vector2(0, 11), "%d" % ceili(Game.swap_wait), 28, Color.WHITE, 0.5)
		if other.level > 0:
			_text(spot + Vector2(32, -26), "+%d" % other.level, 22, Color("ffe27a"), 0.5)
		if left <= 0.0 and Game.main.player.linked(): # 지금 바꾸면 연계가 된다
			var tint := Color(Weapons.DATA[Game.weapon].spark)
			var k := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.018)
			draw_arc(spot, 50 + 5 * k, 0, TAU, 48, Color(tint, 0.95), 6 + 3 * k)
			_text(spot + Vector2(-58, -24), "연계!  " + Weapons.LINK[Game.weapon].name, 25, tint.lerp(Color.WHITE, 0.3 * k), 1.0)
		_text(spot + Vector2(-58, 10), Game.key_text("swap") + "  " + Weapons.DATA[other.id].swap, 22, Color("ffd23a") if left <= 0 else Color("9aa4c4"), 1.0)
	_text(at + Vector2(-88, 54), Game.key_text("skill") + "  " + info.skill, 24, Color("8ff0ff") if wait <= 0 else Color("9aa4c4"), 1.0)


## 왼쪽 위: 이번 장에서 어디까지 왔는지
func _road() -> void:
	_text(Vector2(40, 60), "%d장  %s%s" % [Game.stage, Game.STAGE[Game.stage], "   ·  실전" if Game.hard else ""], 28, Color("ffb0b8") if Game.hard else Color.WHITE)
	var x := 54.0
	for i in Game.FLOW.size():
		var here := i == Game.step
		var past := i < Game.step
		var r := {fight = 9.0, shop = 14.0, elite = 14.0, boss = 19.0}[Game.FLOW[i]] as float
		if i > 0:
			draw_line(Vector2(x - 30, 92), Vector2(x - r - 2, 92), Fx.LINE, 6)
		if here:
			draw_circle(Vector2(x, 92), r + 8, Color("fff6c8"))
		draw_circle(Vector2(x, 92), r + 4, Fx.LINE)
		match Game.FLOW[i]:
			"fight": draw_circle(Vector2(x, 92), r, Color("ff5a6a") if here else Color("8a7aa8") if past else Color("f4ecff"))
			"shop": draw_texture_rect(_icon.coin, Rect2(x - 17, 75, 34, 34), false, Color(0.6, 0.55, 0.7) if past else Color.WHITE)
			"elite":
				draw_circle(Vector2(x, 92), r, Color("ffb84d") if not past else Color("8a7aa8"))
				draw_circle(Vector2(x, 92), 7, Fx.LINE)
			"boss":
				draw_circle(Vector2(x, 92), r, Color("f4ecff"))
				draw_circle(Vector2(x, 92), 12, Color("a03ae0"))
				draw_circle(Vector2(x, 92), 5, Fx.LINE)
		x += r + 34
