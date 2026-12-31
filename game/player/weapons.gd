class_name Weapons
extends RefCounted
## 무기 여덟 가지의 성격. 동작은 units/neeyu 안에 "무기/동작"으로 들어 있고, 여기에는 판정과 피해만 있다.
## hits: 동작 → [판정 범위(앞쪽이 +x, 발밑이 0), 피해, 밀어내는 힘, 히트스톱, 흔들림, (세게)]. 세게 = 방패를 뚫고 큰 효과
## dash(hits 안) 돌진으로 들이받는 판정 · dash(무기) 돌진의 [빠르기, 시간]. 없으면 player.gd의 값
## charge 공격 키를 누르고 있으면 힘을 모은다. 다 차는 데 걸리는 초
## speed 동작 빠르기 · sound·spark 맞을 때의 소리와 빛줄기 색 · walk 땅에서 공격하며 걸을 수 있다 · heavy 휘두르는 중에는 돌진으로 끊지 못하고, 다 내려찍은 뒤부터 끊을 수 있음 · cool 스킬 재사용 시간
## swap 이 무기로 바꿔 드는 순간 한 번 나가는 교체 스킬. 보통 스킬보다 조금 세고, 판정은 hits.swap과 hits.swap_slam에 있다
## clip 한 번에 장전하는 발 수(돌진하면 바로 장전) · air 땅을 딛지 않고 이어 할 수 있는 공중 공격 횟수 · back 등 뒤에서 칠 때 피해 배율 · after_dash 돌진 직후에 치면 나가는 동작 · stab 찌르는 줄기의 길이 · parry 돌진으로 공격을 흘리면 튕겨내고 hits.counter로 반격한다

const LIST := ["sword", "spear", "hammer", "staff", "bow", "gun", "glove", "dagger"]
const MAX_LEVEL := 6

const DATA := {
	sword = {name = "기본 검", sound = "slice", spark = "9be8ff", about = "빠르고 고른 3연속 베기", skill = "초승달", skill_about = "꿰뚫는 검기를 날린다", swap = "회오리 베기", swap_about = "돌면서 베고 나아가 양쪽으로 검기를 날린다", cool = 4.0, speed = 1.12, price = 25, hits = {
		swap = [Rect2(-190, -300, 380, 310), 14.0, Vector2(90, -210), 0.04, 0.3, true],
		swap_slam = [Rect2(-90, -190, 330, 210), 30.0, Vector2(460, -330), 0.11, 0.6, true],
		attack1 = [Rect2(-30, -206, 202, 221), 11.5, Vector2(230, -90), 0.055, 0.26],
		attack2 = [Rect2(-30, -236, 197, 246), 12.5, Vector2(260, -220), 0.06, 0.3],
		attack3 = [Rect2(-162, -296, 334, 266), 10.0, Vector2(120, -260), 0.04, 0.22],
		slam = [Rect2(-70, -176, 302, 196), 25.0, Vector2(520, -330), 0.11, 0.6, true],
		air_attack = [Rect2(-50, -206, 212, 251), 12.5, Vector2(200, -160), 0.05, 0.26],
		skill = [Rect2(-40, -226, 242, 241), 18.0, Vector2(300, -160), 0.06, 0.35],
	}},
	spear = {name = "눈꼬챙이 창", sound = "stab", spark = "b9f0ff", about = "멀리 찌르고 돌진한다", skill = "꿰뚫기", skill_about = "무적으로 적을 뚫고 돌진한다", swap = "창 숲", swap_about = "땅을 찔러 양옆으로 창을 솟게 한다", cool = 5.0, speed = 1.12, price = 30, hits = {
		swap = [Rect2(-20, -170, 290, 180), 44.0, Vector2(160, -260), 0.07, 0.4, true],
		attack1 = [Rect2(0, -154, 258, 114), 13.5, Vector2(190, -60), 0.05, 0.22],
		attack2 = [Rect2(0, -169, 268, 134), 9.5, Vector2(120, -60), 0.04, 0.2],
		attack3 = [Rect2(-10, -164, 268, 134), 12.0, Vector2(340, -170), 0.06, 0.34],
		air_attack = [Rect2(0, -134, 203, 184), 15.0, Vector2(180, -120), 0.055, 0.28],
		skill = [Rect2(-40, -174, 308, 154), 17.0, Vector2(140, -120), 0.045, 0.35, true],
	}},
	hammer = {name = "왕눈 망치", sound = "crunch", spark = "ffd23a", about = "느리지만 강하게 내려찍는다", skill = "눈사태", skill_about = "뛰어올라 땅을 갈라 버린다", swap = "눈알 홈런", swap_about = "쳐올려 날리고, 통통 튀는 눈알을 날려 보낸다", cool = 7.0, speed = 1.08, heavy = true, dash = [1750.0, 0.14], price = 35, hits = {
		swap = [Rect2(-50, -290, 280, 300), 92.0, Vector2(760, -620), 0.17, 0.95, true],
		dash = [Rect2(-20, -150, 190, 150), 18.0, Vector2(430, -230), 0.08, 0.5, true],
		attack1 = [Rect2(-20, -217, 219, 232), 34.0, Vector2(360, -260), 0.12, 0.6, true],
		attack2 = [Rect2(-20, -247, 229, 262), 40.0, Vector2(300, -380), 0.13, 0.66, true],
		attack3 = [Rect2(-40, -227, 264, 242), 40.0, Vector2(300, -300), 0.08, 0.5, true],
		slam = [Rect2(-60, -197, 344, 217), 44.0, Vector2(640, -420), 0.17, 0.95, true],
		air_attack = [Rect2(-74, -150, 158, 90), 10.0, Vector2(40, 900), 0.0, 0.15], # 떨어지며 스친 적은 함께 끌어내린다
		air_slam = [Rect2(-120, -150, 330, 170), 46.0, Vector2(480, -460), 0.17, 1.0, true],
		skill = [Rect2(-60, -237, 274, 252), 30.0, Vector2(300, -300), 0.06, 0.5, true],
	}},
	staff = {name = "눈망울 지팡이", sound = "zap", spark = "c9a0ff", about = "멀리서 마법을 쏜다", skill = "눈동자 떼", skill_about = "적을 쫓는 눈동자를 풀어놓는다", swap = "눈 결계", swap_about = "눈동자들이 몸 둘레를 돌며 적과 탄환을 막는다", cool = 7.0, speed = 1.1, walk = true, price = 35, hits = {}},
	bow = {name = "눈초리 활", sound = "stab", spark = "ffe9a0", about = "가장 멀리 쏘고, 누르고 있으면 세게 쏜다", skill = "화살비", skill_about = "적의 머리 위로 화살을 쏟는다", swap = "뒤돌려 쏘기", swap_about = "뒤로 뛰어 물러나며 부채꼴로 세 번 쏜다", cool = 6.0, speed = 1.12, charge = 0.75, price = 30, hits = {}},
	gun = {name = "눈총", sound = "stab", spark = "ffb84d", about = "가까울수록 아픈 산탄. 네 발 쏘면 장전하고, 돌진하면 바로 장전된다", skill = "눈알 포탄", skill_about = "크게 터지는 눈알을 쏜다", swap = "눈알 난사", swap_about = "위아래로 훑으며 마구 쏘고, 장전까지 끝낸다", cool = 6.0, speed = 1.1, clip = 4, air = 4, price = 35, hits = {}},
	glove = {name = "눈탱이 권갑", sound = "punch", spark = "ffe14a", about = "어퍼컷으로 띄워 공중에서 잇고, 돌진으로 공격을 받으면 튕겨내며 반격한다", skill = "밤탱이 만들기", skill_about = "정신없이 두들기다 날려 버린다", swap = "땅 울리기", swap_about = "뛰어올라 땅을 내리쳐 둘레의 적을 띄운다", cool = 6.0, speed = 1.15, air = 3, after_dash = "attack4", parry = true, stab = 150.0, price = 30, hits = {
		swap_slam = [Rect2(-190, -170, 400, 190), 84.0, Vector2(70, -880), 0.17, 0.95, true],
		attack1 = [Rect2(-10, -130, 146, 100), 11.5, Vector2(70, -40), 0.045, 0.2],
		attack2 = [Rect2(-10, -135, 150, 105), 14.5, Vector2(90, -50), 0.055, 0.26],
		attack3 = [Rect2(-10, -135, 154, 110), 8.0, Vector2(50, -40), 0.035, 0.2],
		attack4 = [Rect2(-20, -200, 150, 200), 25.0, Vector2(50, -860), 0.12, 0.55, true],
		counter = [Rect2(-70, -215, 235, 225), 42.0, Vector2(70, -880), 0.17, 0.85, true],
		air_attack = [Rect2(-25, -160, 165, 170), 9.5, Vector2(60, -400), 0.045, 0.24],
		skill = [Rect2(-10, -150, 176, 140), 7.0, Vector2(16, -30), 0.03, 0.24],
		finish = [Rect2(-20, -170, 210, 170), 42.0, Vector2(760, -380), 0.16, 0.9, true],
	}},
	dagger = {name = "속눈썹 쌍단검", sound = "slice", spark = "d9a8ff", about = "가장 빠른 5연속 베기. 등 뒤에서 치면 1.5배", skill = "눈 깜짝할 새", skill_about = "적들의 등 뒤로 순간이동하며 벤다", swap = "돌아오는 칼날", swap_about = "사방으로 던진 단검이 되돌아오며 한 번 더 벤다", cool = 6.0, speed = 1.2, back = 1.5, stab = 190.0, price = 30, hits = {
		swap = [Rect2(-120, -190, 260, 200), 14.0, Vector2(60, -160), 0.05, 0.3],
		dash = [Rect2(-20, -140, 120, 140), 9.0, Vector2(40, -60), 0.04, 0.25],
		attack1 = [Rect2(-20, -180, 164, 185), 7.0, Vector2(80, -40), 0.025, 0.16],
		attack2 = [Rect2(-20, -180, 170, 185), 7.0, Vector2(80, -60), 0.025, 0.16],
		attack3 = [Rect2(-20, -190, 164, 195), 7.5, Vector2(80, -90), 0.025, 0.18],
		attack4 = [Rect2(-10, -140, 180, 110), 6.0, Vector2(60, -40), 0.025, 0.2],
		attack5 = [Rect2(-30, -210, 200, 220), 11.0, Vector2(260, -180), 0.06, 0.42],
		air_attack = [Rect2(-110, -190, 220, 230), 7.0, Vector2(80, -200), 0.04, 0.22],
	}},
}


## 무기 연계: 이 무기로 때리다가 다른 무기로 바꿔 들면, 교체 스킬에 더해 이 무기의 기운이 때리던 적을 한 번 더 친다. 하는 일은 player.gd의 _echo_step
## name 화면에 뜨는 이름 · about 하는 일 · each 피해 한 번 · steps 몇 번에 나누어 · gap 그 사이
const LINK := {
	sword = {name = "쌍초승달", about = "검기 셋이 엇갈려 지나간다", each = 16.0, steps = 3, gap = 0.1},
	spear = {name = "솟는 창끝", about = "발밑에서 창 셋이 솟아 띄운다", each = 24.0, steps = 1, gap = 0.0},
	hammer = {name = "땅울림", about = "땅이 터지고 잠깐 어지러워한다", each = 52.0, steps = 1, gap = 0.0},
	glove = {name = "그림자 어퍼컷", about = "커다란 주먹이 하늘로 쳐올린다", each = 48.0, steps = 1, gap = 0.0},
	dagger = {name = "남은 칼자국", about = "보이지 않는 칼이 다섯 번 벤다", each = 10.0, steps = 5, gap = 0.055},
	gun = {name = "화약 냄새", about = "작은 폭발이 세 번 이어진다", each = 13.0, steps = 3, gap = 0.1},
	staff = {name = "쫓는 눈동자", about = "눈동자 다섯이 적을 쫓는다", each = 8.0, steps = 1, gap = 0.0},
	bow = {name = "늦은 화살비", about = "머리 위로 화살이 쏟아진다", each = 7.0, steps = 6, gap = 0.05},
}


## 강화 단계의 빛깔: 하늘 → 연두 → 금 → 분홍 → 보라 → 무지개
const GLOW := ["", "7fe4ff", "9eff5a", "ffd23a", "ff7ac8", "b98cff", ""]


static func glow() -> Color:
	if Game.level <= 0:
		return Color(DATA[Game.weapon].spark)
	if Game.level >= MAX_LEVEL:
		return Color.from_hsv(fposmod(Time.get_ticks_msec() * 0.0009, 1.0), 0.6, 1.0)
	return Color(GLOW[Game.level])


static var _icons := {} # 들고 있지 않으면 그리는 도중에 그림이 풀려 하얗게 나온다


static func icon(id: String, level: int) -> Texture2D:
	var file := "res://player/art/w_%s%s.png" % [id, "_%d" % level if level > 0 else ""]
	if not _icons.has(file):
		_icons[file] = load(file)
	return _icons[file]


## 진열대에 적는, 3단계에서 스킬에 더해지는 것
const STRONG := {spear = "지나간 길이 터진다", gun = "포탄이 갈라져 또 터진다", glove = "마지막 주먹이 날아간다", dagger = "벤 자리가 한꺼번에 터진다"}


static func upgrade_price(level: int) -> int:
	return 20 + level * 14
