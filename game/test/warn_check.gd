extends "res://test/boss_check.gd"
## 붉은 경고가 뜨고 아프기까지 실제로 몇 초인지 잰다. godot --headless --path game --fixed-fps 60 -s test/warn_check.gd -- 묶음=knight [하드] [성남]
## 너무 짧은 것(줄 0.75, 기둥·바닥 0.8, 떨어지는 것 0.85, 전조 0.8(이어지는 타 0.5), 안전한 자리 1.7초보다 짧은 것)과, 안전한 자리까지 걸어갈 시간이 모자란 것을 잡는다.
const LEAST := {line = 0.75, column = 0.8, ground = 0.8, slant = 0.8, spot = 1.7, fall = 0.85, omen = 0.8, next = 0.5} ## omen 붉은 전조, next 이어지는 두 번째부터
const WALK := 318.0
const REACT := 0.35

func one(b: Node, id: String, form: int) -> void:
	for i in 200:
		if b.mode == b.MOVE and b._marks.is_empty() and get_nodes_in_group("dangers").is_empty() and get_nodes_in_group("shots").is_empty():
			break
		await wait(1)
	b.rage = opt.has("성남")
	b.position = Vector2(main.room.width() / 2 + 180, 1024)
	b.velocity = Vector2.ZERO
	p.place(Vector2(main.room.width() / 2 - 200, 1024))
	await wait(3)
	b._turn(-1)
	b._begin(id)
	var seen := {}
	var least := {}
	var omens := {}
	var t := 0
	while (b.mode != b.MOVE or not get_nodes_in_group("dangers").is_empty()) and t < 1100:
		p.invincible = 9.0
		await wait(1)
		t += 1
		for d: Node in get_nodes_in_group("dangers"):
			if "style" in d and not "spots" in d and d.damage <= 0:
				continue
			if not seen.has(d):
				seen[d] = t
				if "spots" in d: # 가장 가까운 안전한 자리까지 걸어가는 시간
					var far := 1e9
					for s: float in d.spots:
						far = minf(far, absf(s - p.position.x) - d.wide / 2 + 20)
					d.set_meta("need", REACT + maxf(far, 0) / WALK)
			elif seen[d] >= 0 and d._on:
				var took: float = (t - seen[d]) / 60.0
				seen[d] = -1
				var kind := "spot" if "spots" in d else "ground" if d.style == "floor" else "line" if absf(d.from.y - d.to.y) < 2 else "column" if absf(d.from.x - d.to.x) < 2 else "slant"
				least[kind] = minf(least.get(kind, 9.0), took)
				if d.has_meta("need") and took < d.get_meta("need"):
					bad += 1
					print("  %s: 걸어가는 데 %.2f초인데 경고는 %.2f초 ← 모자람" % [id, d.get_meta("need"), took])
		if b.mode == b.ATTACK:
			var list: Array = b._omens()
			for i in list.size():
				if b.time >= list[i][1] and b.time < list[i][2]:
					omens[i] = omens.get(i, 0) + 1
		for m: Array in b._marks:
			if not seen.has(m[0]):
				seen[m[0]] = -1
				least["fall"] = minf(least.get("fall", 9.0), m[1])
	for i: int in omens:
		if move_again(b):
			omens[i] = omens[i] / (b._spec().get("again", [0, 0])[int(b.rage)] + (b._spec().get("harder", 0) if game.hard else 0) + 1)
		var key := "omen" if i == 0 or b._omens()[i][1] < b._omens()[0][2] else "next"
		least[key] = minf(least.get(key, 9.0), omens[i] / 60.0)
	if least.is_empty():
		bad += 1
		print("%s %s 전조 없음 ← 확인" % [b.kind, id])
	for kind: String in least:
		var short: bool = least[kind] < LEAST[kind] - 0.02
		bad += int(short)
		print("%s %s %s 경고 %.2f초 (공격 전체 %.1f초)%s" % [b.kind, id, kind, least[kind], t / 60.0, " ← 짧음" if short else ""])

func move_again(b: Node) -> bool:
	return b._spec().has("again") or game.hard and b._spec().has("harder")
