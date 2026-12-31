extends Node
## 어디서나 쓰는 것: 조작 키, 한 판의 상태(체력·금화·공격력), 히트스톱, 화면 흔들림, 소리.

signal changed
signal damaged(mob: Mob, amount: float) ## 적이 맞았다

## 동작마다 처음 키. 맨 앞이 화면에 보이는 대표 키이고 설정(key_menu.gd)에서 바꾼다. 나머지는 함께 쓸 수 있는 키다
const KEYS := {
	left = [KEY_LEFT, KEY_A], right = [KEY_RIGHT, KEY_D], down = [KEY_DOWN, KEY_S],
	attack = [KEY_X, KEY_J], jump = [KEY_C, KEY_SPACE, KEY_K], dash = [KEY_Z, KEY_SHIFT, KEY_L], skill = [KEY_V, KEY_U, KEY_I], interact = [KEY_UP, KEY_F, KEY_W],
	swap = [KEY_Q, KEY_TAB, KEY_O], potion = [KEY_E, KEY_R, KEY_P],
}
const PADS := {
	left = JOY_BUTTON_DPAD_LEFT, right = JOY_BUTTON_DPAD_RIGHT, down = JOY_BUTTON_DPAD_DOWN,
	attack = JOY_BUTTON_X, jump = JOY_BUTTON_A, dash = JOY_BUTTON_RIGHT_SHOULDER, interact = JOY_BUTTON_Y, skill = JOY_BUTTON_B, swap = JOY_BUTTON_LEFT_SHOULDER, potion = JOY_BUTTON_RIGHT_STICK,
}

## 한 스테이지의 순서
const FLOW := ["fight", "fight", "fight", "shop", "elite", "fight", "fight", "fight", "shop", "boss"]
const STAGE := ["", "눈꺼풀 숲", "눈물 굴", "감긴 눈의 성"]
const POOL := {1: "f", 2: "c", 3: "t"} ## 스테이지마다 싸우는 방 8개(f1~f8 …) 가운데 6개를 골라 지나간다
const ROOMS := 8
const CAPTAINS := ["knight", "archer", "warrior", "mage", "assassin"] ## 군단장 다섯. 한 판에서 같은 군단장을 다시 만나지 않는다
const SWAP_COOL := 8.0
const HEAL := 40.0 ## 물약 하나가 채우는 체력. 최대 체력과 상관없이 늘 같다
const SAVE := "user://save.json"
const REWARDS := ["gold", "heal", "power", "max"]

var stage := 1
var step := -1 ## FLOW의 몇 번째 방인지. -1은 준비 장소
var seen := [] ## 이번 판에 이미 지나온 방
var met := [] ## 이번 판에 이미 만난 군단장
var hard := false ## 실전(하드 모드)
var saved := {eyes = 0, grown = {}, cleared = false, hard_cleared = false, ended = false, runs = 0, told = false, tale = false, trained = false, keys = {}} ## 판이 끝나도 남는 것
var trial := "" ## 시험 스크립트용: 군단장 방에 이 군단장이 나온다(test/bot.gd)
var keep := true ## 저장 파일에 쓸지. 시험 스크립트에서는 쓰지 않는다
var main: Main
var hp := 100.0
var max_hp := 100.0
var power := 1.0
var coins := 0
var bag := [{id = "sword", level = 0, wait = 0.0}] ## 들고 다니는 무기(둘까지). 강화 단계와 스킬 대기는 무기마다 따로다
var hand := 0 ## 지금 손에 든 것
var weapon: String:
	get: return bag[hand].id
	set(v): bag[hand].id = v
var level: int:
	get: return bag[hand].level
	set(v): bag[hand].level = v
var skill_wait: float:
	get: return bag[hand].wait
	set(v): bag[hand].wait = v
var swap_wait := 0.0
var potions := 0
var revived := false ## 예비 전원을 이미 썼는지
var gems := 0 ## 이번 판에 모은 눈구슬
var spare := "" ## 무기고 열쇠로 이번에 받을 무기
var kills := 0
var spent := 0.0 ## 이번 판에 걸린 시간(초). 준비 장소에 있는 동안과 멈춤 화면은 세지 않는다
var trauma := 0.0 ## 화면 흔들림 세기(0~1)
var font: Font = SystemFont.new()
var touch := false ## 화면을 만져서 하는 중(core/touch.gd). 글자 안내도 단추 이름으로 바뀐다
var real_delta := 0.0 ## 멈춤·느려짐과 상관없이 실제로 흐른 시간. 화면 흔들림처럼 멈춘 동안에도 움직일 것에 쓴다
var combo := 0 ## 끊기지 않고 이어 때린 횟수
var _combo_time := 0.0
var _stop := 0.0
var _slow := 0.0
var _slow_rate := 1.0
var test_rate := 1.0 ## 무기 시험장에서 느리게 볼 때
var _hit_sound := 0.0
var _sounds := {}
var _voices: Array[AudioStreamPlayer] = []


func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if web_look():
		font = bundled("sans", 700)
	else:
		font.font_names = PackedStringArray(["Malgun Gothic", "Noto Sans CJK KR", "Apple SD Gothic Neo"])
		font.font_weight = 700
	touch = OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile")
	for action: String in KEYS:
		InputMap.add_action(action, 0.4)
		if not PADS.has(action):
			continue
		var b := InputEventJoypadButton.new()
		b.button_index = PADS[action]
		InputMap.action_add_event(action, b)
	for side: Array in [["left", -1.0], ["right", 1.0]]:
		var m := InputEventJoypadMotion.new()
		m.axis = JOY_AXIS_LEFT_X
		m.axis_value = side[1]
		InputMap.action_add_event(side[0], m)
	InputMap.add_action("pause") # Esc는 바꿀 수 없다
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	InputMap.action_add_event("pause", esc)
	var start := InputEventJoypadButton.new()
	start.button_index = JOY_BUTTON_START
	InputMap.action_add_event("pause", start)
	keep = get_tree().get_script() == null
	if keep and FileAccess.file_exists(SAVE):
		var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if old is Dictionary:
			saved.merge(old, true)
	bind_keys()
	for file in DirAccess.get_files_at("res://sound"): # 내보낸 게임에는 .import만 남는다
		var id := file.get_slice(".", 0)
		if not _sounds.has(id):
			_sounds[id] = load("res://sound/%s.wav" % id)
	for i in 14:
		var v := AudioStreamPlayer.new()
		add_child(v)
		_voices.append(v)


## 웹에는 PC 글꼴이 없어서 함께 넣은 글꼴을 쓴다. PC에서 미리 보려면 -- 웹글꼴
func web_look() -> bool:
	return OS.has_feature("web") or "웹글꼴" in OS.get_cmdline_user_args()


func bundled(id: String, weight: int) -> Font:
	var f := FontVariation.new()
	f.base_font = load("res://fonts/%s.ttf" % id)
	f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
	return f


func _fight(n: int) -> String:
	var left := range(1, ROOMS + 1).map(func(i: int) -> String: return "%s%d" % [POOL[n], i]).filter(func(id: String) -> bool: return id not in seen)
	return left.pick_random()


## 지금 방에서 이어지는 문들 [[종류, 방], …]
func next_doors() -> Array:
	var kinds := REWARDS.duplicate()
	kinds.shuffle()
	if step == FLOW.size() - 1:
		return [["next", _fight(stage + 1)]] if stage < 3 else [["end" if hard else "home", "camp"]]
	if step < 0:
		var ways := [["start", _fight(1) if saved.runs > 0 else "f1"], ["lab", "lab"]]
		ways.append(["hard", _fight(1)]) # 노멀을 깨기 전에는 잠겨 있다
		ways.append(["training", "training"])
		return ways
	match FLOW[step + 1]:
		"shop": return [["shop", "shop%d" % stage]]
		"elite": return [["elite", "elite%d" % stage]]
		"boss": return [["boss", "boss%d" % stage]]
	var one := _fight(stage)
	var two := one
	while two == one:
		two = _fight(stage)
	return [[kinds[0], one], [kinds[1], two]]


## 문을 지나 방을 옮길 때마다 부른다. how는 지나온 문의 종류
func move_on(id: String, how := "") -> void:
	if id in ["camp", "training"]:
		reset_run()
		return
	if id == "lab": # 들고 있던 무기와 강화는 그대로 가져간다
		_keep_bag()
		return
	if step < 0:
		hard = how == "hard"
		saved.runs += 1
		store()
	step += 1
	if step >= FLOW.size():
		step = 0
		stage += 1
	seen.append(id)


## 들고 있던 무기만 남기고 새로 시작한다
func _keep_bag() -> void:
	var had := bag.duplicate(true)
	var held := hand
	reset_run()
	bag = had
	hand = held
	for b: Dictionary in bag:
		b.wait = 0.0
	potions = max_potions()
	changed.emit()


## 시험용: 그 방에 있을 차례로 맞춘다
func jump_to(id: String) -> void:
	step = -1
	if id in ["camp", "lab", "training"]:
		return
	var n := int(id.right(1))
	stage = n if id.length() > 2 else {"f": 1, "c": 2, "t": 3}[id[0]]
	step = 3 if id.begins_with("shop") else 4 if id.begins_with("elite") else 9 if id.begins_with("boss") else 2 if n < 5 else 7
	seen = [id]


## 이번 판에 아직 만나지 않은 군단장
func next_captain() -> String:
	if trial:
		return trial
	var one: String = CAPTAINS.filter(func(id: String) -> bool: return id not in met).pick_random()
	met.append(one)
	return one


## 스테이지가 깊어질수록 몹의 체력과 피해가 커진다
func mob_hp() -> float:
	return [1.0, 1.0, 1.4, 1.75][stage] * (1.45 if hard else 1.0)


## 군단장과 보스의 체력. 공격력 문(+15%씩)과 무기 강화가 쌓이는 만큼 잡몹보다 가파르게 는다
func boss_hp() -> float:
	return [1.0, 1.0, 1.8, 2.5][stage] * (1.45 if hard else 1.0)


func harm() -> float:
	return [1.0, 0.8, 0.92, 1.02][stage] * (1.3 if hard else 1.0)


func reset_run() -> void:
	stage = 1
	step = -1
	hard = false
	seen.clear()
	met.clear()
	coins = 0
	kills = 0
	spent = 0.0
	gems = 0
	spare = ""
	outfit()


## 끝까지 깼을 때 적는 기록 [[이름, 값], …]
func record() -> Array:
	return [["걸린 시간", "%d분 %02d초" % [int(spent) / 60, int(spent) % 60]], ["쓰러뜨린 눈까리", "%d" % kills],
		["함께한 무기", " · ".join(bag.map(func(b: Dictionary) -> String: return Weapons.DATA[b.id].name + (" +%d" % b.level if b.level else "")))]]


## 영구 성장을 반영해 새 기체를 차린다
func outfit() -> void:
	max_hp = 100.0 + 10.0 * grown("life")
	hp = max_hp
	power = 1.0 + 0.05 * grown("power")
	potions = grown("flask")
	revived = false
	swap_wait = 0.0
	hand = 0
	bag = [{id = "sword", level = grown("edge"), wait = 0.0}]
	if grown("arm") > 0:
		if spare == "":
			spare = Weapons.LIST.filter(func(id: String) -> bool: return id != "sword").pick_random()
		bag.append({id = spare, level = grown("edge"), wait = 0.0})
	changed.emit()


## 영구 성장을 몇 단계 했는지
func grown(id: String) -> int:
	return int(saved.grown.get(id, 0))


## 그 동작의 대표 키
func key_of(action: String) -> Key:
	return int(saved.keys.get(action, KEYS[action][0])) as Key


## 대표 키 말고 함께 쓸 수 있는 키. 다른 동작이 대표 키로 가져간 것은 뺀다
func spare_keys(action: String) -> Array:
	var used := KEYS.keys().map(key_of)
	return KEYS[action].slice(1).filter(func(k: Key) -> bool: return k not in used)


func bind_keys() -> void:
	for action: String in KEYS:
		for e in InputMap.action_get_events(action):
			if e is InputEventKey:
				InputMap.action_erase_event(action, e)
		for k: Key in [key_of(action)] + spare_keys(action):
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(action, e)
	if main and main.room:
		main.room.queue_redraw() # 허공에 적힌 안내 글


## 대표 키를 바꾼다. 다른 동작의 대표 키였으면 서로 바꾸고 그 동작을 돌려준다
func rebind(action: String, key: Key) -> String:
	var mine := key_of(action)
	var other := ""
	for a: String in KEYS:
		if a != action and key_of(a) == key:
			other = a
			saved.keys[a] = mine
	saved.keys[action] = key
	bind_keys()
	store()
	return other


func reset_keys() -> void:
	saved.keys = {}
	bind_keys()
	store()


## 조작에 쓰고 있는 키인가. 시험용 키와 겹치면 조작이 먼저다
func is_control(event: InputEvent) -> bool:
	return KEYS.keys().any(func(a: String) -> bool: return event.is_action(a))


const KEY_WORDS := {KEY_LEFT: "←", KEY_RIGHT: "→", KEY_UP: "↑", KEY_DOWN: "↓", KEY_SPACE: "스페이스", KEY_ENTER: "Enter", KEY_SEMICOLON: ";", KEY_APOSTROPHE: "'", KEY_COMMA: ",", KEY_PERIOD: ".", KEY_SLASH: "/", KEY_BACKSLASH: "\\", KEY_BRACKETLEFT: "[", KEY_BRACKETRIGHT: "]", KEY_MINUS: "-", KEY_EQUAL: "=", KEY_QUOTELEFT: "`"}

func key_name(key: Key) -> String:
	return KEY_WORDS.get(key, OS.get_keycode_string(key).replace("Kp ", "숫자판 "))


func key_text(action: String) -> String:
	if touch:
		return Touch.NAMES[action]
	return key_name(key_of(action))


## 글 속의 {attack} 같은 자리를 지금 키로 바꾼다
func keyed(text: String) -> String:
	for action: String in KEYS:
		text = text.replace("{%s}" % action, key_text(action))
	return text


func store() -> void:
	if keep:
		FileAccess.open(SAVE, FileAccess.WRITE).store_string(JSON.stringify(saved))


func add_eyes(v: int) -> void:
	saved.eyes += v
	if v > 0:
		gems += v
	store()
	changed.emit()


func max_potions() -> int:
	return 3 + grown("belt")


## 물약을 마신다. 마셨으면 참
func drink() -> bool:
	if potions <= 0 or hp >= max_hp:
		return false
	potions -= 1
	add_hp(HEAL)
	return true


## 새 무기를 얻는다. 손이 비면 하나 더 들고, 둘 다 있으면 손에 든 것과 바꾼다. 내려놓은 무기를 돌려준다
func take_weapon(id: String, grade: int) -> Dictionary:
	var one := {id = id, level = grade, wait = 0.0}
	if bag.size() < 2:
		bag.append(one)
		hand = bag.size() - 1
		return {}
	var old: Dictionary = bag[hand]
	bag[hand] = one
	return old


func has_weapon(id: String) -> bool:
	return bag.any(func(b: Dictionary) -> bool: return b.id == id)


## 공격 피해에 곱하는 값
func attack_rate() -> float:
	return power * (1.0 + 0.2 * level)


func add_hp(v: float) -> void:
	hp = clampf(hp + v, 0.0, max_hp)
	changed.emit()


func add_coins(v: int) -> void:
	coins += v
	changed.emit()


## 맞는 순간 화면 전체를 아주 잠깐 멈춘다
func hitstop(seconds: float) -> void:
	_stop = maxf(_stop, seconds)


## 마지막 한 마리를 쓰러뜨렸을 때처럼 잠깐 느리게 흐른다
func slow(seconds: float, rate: float) -> void:
	_slow = maxf(_slow, seconds)
	_slow_rate = rate


## 때린 쪽으로 화면을 툭 민다. power 0.3 가볍게 ~ 1 세게. 패드도 떨린다
func kick(toward: Vector2, power: float) -> void:
	main.kick(toward.normalized(), power)
	for pad in Input.get_connected_joypads():
		Input.start_joy_vibration(pad, power * 0.6, power * 0.9 if power > 0.6 else 0.0, 0.07 + 0.12 * power)


## 맞는 소리. 무기마다 다른 소리를 겹치고, 이어 때릴수록 조금씩 높아진다
func hit_sound(heavy: bool) -> void:
	combo += 1
	_combo_time = 1.3
	if _hit_sound > 0.0: # 여럿이 한꺼번에 맞아도 소리는 한 번
		return
	_hit_sound = 0.035
	var up := 1.0 + 0.025 * minf(combo - 1, 8)
	sfx("hit_big" if heavy else "hit", -3.0, 0.05, up)
	sfx(Weapons.DATA[weapon].sound, -3.0 if heavy else -5.0, 0.06, up)
	if heavy:
		sfx("thump", 1.0, 0.04)


func shake(amount: float) -> void:
	trauma = minf(1.0, maxf(trauma, amount))


func _process(delta: float) -> void:
	# 속도는 여기서만 바꾼다. 그래야 이 delta에 곱해진 값이 지금의 time_scale과 같다
	real_delta = delta / Engine.time_scale
	if not get_tree().paused:
		for b: Dictionary in bag:
			b.wait = maxf(0.0, b.wait - delta)
		swap_wait = maxf(0.0, swap_wait - delta)
		if step >= 0 and hp > 0 and main and main.cut == null and main.tale == null and not main.hud.win:
			spent += real_delta
	_hit_sound -= real_delta
	_combo_time -= delta
	if _combo_time <= 0.0:
		combo = 0
	if _stop > 0.0:
		_stop -= real_delta
	elif _slow > 0.0:
		_slow -= real_delta
	Engine.time_scale = 0.04 if _stop > 0.0 else minf(_slow_rate, test_rate) if _slow > 0.0 else test_rate # 완전히 멈추지 않고 아주 조금씩 파고든다


func sfx(id: String, volume := 0.0, vary := 0.08, pitch := 1.0) -> void:
	if not _sounds.has(id):
		_sounds[id] = load("res://sound/%s.wav" % id)
	for v in _voices:
		if not v.playing:
			v.stream = _sounds[id]
			v.volume_db = volume - 6.0
			v.pitch_scale = pitch * randf_range(1.0 - vary, 1.0 + vary)
			v.play()
			return
