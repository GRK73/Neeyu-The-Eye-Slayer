class_name Growth
extends RefCounted
## 준비 장소에서 눈구슬로 사는 영구 성장. 판이 끝나도 남는다. [이름, 설명, 단계마다 드는 눈구슬]

const LIST := {
	power = ["공격 회로", "공격력 +5%", [12, 20, 30, 45, 60]],
	life = ["장갑 보강", "최대 체력 +10", [12, 20, 30, 45, 60]],
	edge = ["무기 벼리기", "처음 받는 무기가 +1강 더 강해진 채로 나온다", [35, 80]],
	arm = ["무기고 열쇠", "시작할 때 무작위 무기를 하나 더 받는다", [60]],
	flask = ["예비 물약", "물약을 1개 더 들고 시작한다", [15, 25, 40]],
	belt = ["물약 띠", "물약을 1개 더 들 수 있다 (처음 3개)", [35, 60]],
	revive = ["예비 전원", "한 판에 한 번, 쓰러져도 체력 30으로 다시 일어난다", [110]],
}


## 다음 단계의 값. 다 올렸으면 -1
static func price(id: String) -> int:
	var n: int = Game.grown(id)
	return LIST[id][2][n] if n < LIST[id][2].size() else -1


static func buy(id: String) -> bool:
	var cost := price(id)
	if cost < 0 or Game.saved.eyes < cost:
		return false
	Game.saved.grown[id] = Game.grown(id) + 1
	Game.add_eyes(-cost)
	Game.outfit()
	return true
