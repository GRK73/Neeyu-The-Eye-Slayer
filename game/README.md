# NEEYU The Eye Slayer

Godot 4.7에서 이 폴더를 열고 실행(F5)한다.

| 조작 | 키보드 | 패드 |
| --- | --- | --- |
| 이동 | ← → (A D) | 왼쪽 스틱, 방향 패드 |
| 점프, 2단 점프 | C (Space, K) | A |
| 공격 | X (J) | X |
| 스킬 | V (U, I) | B |
| 무기 교체(싸울 때 8초에 한 번, 교체 스킬이 나간다) | Q | LB |
| 물약(체력 40) | E | 오른쪽 스틱 누르기 |
| 돌진(하는 동안 무적, 1초에 한 번) | Z (Shift, L) | RB |
| 발판에서 내려가기 | ↓ + 점프 | 아래 + A |
| 문 들어가기, 물건 사기 | ↑ (F) | Y |

## 진행

준비 장소에서 나가 시뮬레이션 3장을 깨면 실전이 열린다.

- **훈련장**(`rooms/training.gd`): 처음 켜면 두루마리에 이어 들어간다. 이동부터 돌진, 붉은 자리, 3타, 스킬, 교체, 연계, 물약, 실전 연습까지 13단계를 하나씩 해 보면 격벽이 열린다. 쓰러지지 않고 재화도 나오지 않는다. Esc 멈춤 화면에서 건너뛸 수 있고, 준비 장소의 훈련장 문으로 다시 들어간다. 단계는 `STEPS`, 배치는 `rooms/maps.gd`의 `training`, 확인은 `test/training_check.gd`. 마쳤는지는 `Game.saved.trained`.
- **부르는 이름**: 눈알처럼 생긴 캐릭터(몹, 마을 주민)는 모두 "눈까리"라고 쓴다. 기술 이름(눈알 홈런, 눈알 포탄, 눈알 난사)은 그대로다.
- **키 설정**: Esc(패드 Start)로 게임을 멈추고 키보드 키를 바꾼다(`core/key_menu.gd`). 화면 속 안내도 바꾼 키로 나온다. 위 표는 처음 키다. 확인은 `test/key_check.gd`.
- **휴대폰 조작**(`core/touch.gd`, 멈춤 화면은 `core/touch_menu.gd`): 화면을 만지면 막대와 단추가 나오고, 키보드나 패드를 누르면 사라진다. 단추는 키보드와 같은 동작을 보낸다. 자리와 크기는 `BUTTONS`. 확인은 `test/touch_check.gd`.
- **웹 글꼴**: 웹에는 PC 글꼴이 없어서 `fonts/`의 추린 글꼴을 쓴다. PC에서 미리 보려면 `-- 웹글꼴`. 빌드는 맨 위 폴더의 `web/build.py`가 한다.
- **처음 켰을 때**: 두루마리가 펼쳐지며 배경 이야기가 먹그림 여섯 장면으로 그려진다(X 다음, Esc 건너뛰기). 준비 장소 왼쪽의 두루마리에서 다시 볼 수 있다.
- **한 장**: 일반 방 3개 → 상점 → 군단장 → 일반 방 3개 → 상점 → 보스. 장마다 일반 방 8개 가운데 6개가 겹치지 않게 나온다(모두 24개). 군단장 다섯(철벽 기사·매눈 궁수·핏발 전사·별점 마도·그늘눈 암살) 가운데 한 판에 세 명을 만난다.
- **경고 시간**: 붉은 경고가 뜨고 아프기까지 한 줄은 0.75초, 바닥 전체·기둥은 0.8초, 안전한 자리로 들어가는 공격은 1.7초보다 길게 둔다. 짧으면 공격표(`MOVES`)의 `pace`를 낮춘다(동작과 경고가 함께 느려진다). 재기는 `test/warn_check.gd -- 묶음=boss2 [하드] [성남]`.
- **전조**: 바닥 경고(`Danger`)를 쓰지 않는 공격도 모두 칠 자리를 붉게 보여 준다. 공격표의 `omen`에 [모양, 보이기 시작, 닿는 순간, 자리]를 적고(모양은 `mobs/boss.gd`의 `_omens` 위 설명), `wind`로 때리기 직전만 느리게 한다. 첫 타는 0.8초, 이어지는 타는 0.5초보다 길게. `warn_check.gd`가 전조가 없거나 짧은 공격을 잡는다.
- **안전한 자리로 피하는 공격**: `world/flood.gd`의 `style`(keys 쏟아지는 열쇠, gate 떨어지는 성문, dark 눈이 뜨는 어둠, fire 불길). 화면을 반투명한 색으로 덮지 않는다.
- **딜타임**: 군단장·보스는 공격 하나를 마칠 때마다 서서 숨을 고르고, 세 번째 공격과 필살기 뒤에는 "지쳤다!"며 더 오래 멈추고 1.25배로 아프게 맞는다. 시간은 `mobs/boss.gd`의 `REST`·`REST_TIRED`·`REST_ULT`, 체력은 `BOSSES`의 `hp`, 장마다 곱하는 값은 `core/game.gd`의 `boss_hp()`(잡몹은 `mob_hp()`). 재기는 `test/bot.gd -- 상대=knight 장=1 무기=sword 무적 피하기`.
- **보스**: 1장 마왕의 소환물, 2장 마왕성 문지기, 3장 마왕(두 단계).
- **방 보상**: 문 두 개 중 하나를 고르면 그 방을 정리했을 때 받을 것(금화·물약·공격력·최대 체력)이 달라진다. 정리한 방은 금화를 기본으로 준다.
- **무기**: 둘까지 들고, 세 번째를 집으면 손에 든 것과 바뀐다. 군단장이 남긴 둘 중 하나를 고르거나 상점에서 산다. 강화(+6까지)는 무기마다 따로이고, 한 단계마다 피해 +20%, +3부터 스킬이 커진다.
- **눈구슬**: 싸우면서 저절로 모이고(잡몹은 가끔, 군단장·보스는 많이) 쓰러져도 남는다. 준비 장소의 장치에서 영구 성장(공격력, 체력, 처음 무기 강화, 추가 무기, 물약, 물약 소지량, 부활)에 쓴다. 저장은 `user://save.json`.
- **노멀을 깼을 때**(`core/main.gd`의 `shutdown`): 마왕이 쓰러지면 화면이 멈추고 지직거리다 조각조각 꺼진다(`story/shutdown.gd`) → 유리관에서 깨어난다(`story/waking.gd`) → 대화와 두루마리 → 실전 철문(`rooms/exit_gate.gd`)이 열린다. 두 번째부터는 두루마리와 철문 장면을 뺀다. 화면이 꺼질 때와 깨어날 때는 Esc로 건너뛴다. 철문은 노멀을 깨기 전에는 잠긴 채 보인다. 확인은 `test/clear_shot.gd`.
- **실전을 처음 깼을 때**(`core/main.gd`의 `ending`): 마왕의 눈이 감기고(`story/ending.gd`) → 하늘의 눈도 감기며 알현실에 아침이 밝는다(`world/background.gd`의 `dawn`) → 두루마리 세 장과 끝 글자, 이번 판의 기록 → 아침이 된 준비 장소에 마을 눈까리들이 나와 있다(`rooms/villager.gd`). `saved.ended`가 켜진 뒤로는 나오지 않고, 다시 깨면 문으로 나가 결과 판만 본다. 준비 장소의 아침은 그대로 남는다. 확인은 `test/ending_check.gd`(`-- 다시`, `-- 건너뛰기`).
- **실전**: 몹이 튼튼하고 아프며, 군단장·보스의 몇몇 공격이 달라진다. 잡몹 네 마리마다 한 마리가 변종(재빠른·굳센·터지는·갈라지는)이다.
- **함정**: 가시덩굴, 불 뿜는 석상, 흔들리는 도끼날, 튀는 방석, 터지는 알. 함정은 적도 다치게 한다.

**무기 연계**: 한 무기로 이어서 세 번 맞히고 1.6초 안에 바꿔 들면, 새 무기의 교체 스킬에 앞 무기의 기운이 더해진다(무기 아이콘 옆에 "연계!"가 뜬다). 바로 공격하면 새 무기의 마지막 타부터 나간다. 기운은 검 쌍초승달, 창 솟는 창끝, 망치 땅울림, 권갑 그림자 어퍼컷, 단검 남은 칼자국, 눈총 화약 냄새, 지팡이 쫓는 눈동자, 활 늦은 화살비. 숫자는 `player/weapons.gd`의 `LINK`, 시험은 `test/link_check.gd -- 앞=sword`.

무기의 실제 피해는 `test/damage_check.gd -- 무기=sword+bow [강화=5]`로 잰다. 원거리(활·지팡이·눈총)는 근거리보다 조금 약하게 둔다.

| 무기 | 공격 | 스킬 | 교체 스킬 |
| --- | --- | --- | --- |
| 기본 검 | 빠른 3연속 베기 | 초승달: 꿰뚫는 검기 | 회오리 베기: 돌면서 베고 나아가 양쪽으로 검기를 날린다 |
| 눈꼬챙이 창 | 찌르기 → 두 번 찌르기 → 돌진 찌르기 | 꿰뚫기: 무적 돌진 | 창 숲: 땅을 찔러 양옆으로 창을 솟게 한다 |
| 왕눈 망치 | 느리고 강한 내려찍기, 빈틈이 길지만 돌진으로 끊는다. 돌진은 짧게 들이받아 친다 | 눈사태: 뛰어올라 찍고 양쪽으로 충격파 | 눈알 홈런: 쳐올려 날리고, 통통 튀는 눈알을 날려 보낸다 |
| 눈망울 지팡이 | 마법탄 → 앞쪽 가장 가까운 적의 발밑에서 솟는 기둥 → 세 갈래 마법탄 | 눈동자 떼: 적을 쫓는 눈동자 | 눈 결계: 눈동자들이 몸 둘레를 돌며 적과 탄환을 막는다 |
| 눈초리 활 | 속사 → 이어 쏘기 → 세 갈래. 땅에서 공격을 누르고 있으면 당겼다가 놓을 때 꿰뚫는 화살(천천히 걸을 수 있고, 돌진하면 취소) | 화살비 | 뒤돌려 쏘기: 뒤로 뛰어 물러나며 부채꼴로 세 번 쏜다 |
| 눈총 | 가까울수록 아픈 산탄. 쏠 때마다 밀려나고 공중에서는 아래로 쏘며 떠오른다. 네 발(3타는 두 발)을 쓰면 장전하고, 돌진하면 바로 장전된다 | 눈알 포탄: 크게 터진다 | 눈알 난사: 위아래로 훑으며 마구 쏘고, 장전까지 끝낸다 |
| 눈탱이 권갑 | 연타 → 어퍼컷으로 띄우기. 맞힌 뒤 한 번 더 치면 따라 뛰어올라 공중에서 잇는다. 돌진 직후에 치면 바로 어퍼컷. 돌진으로 공격을 피하면 튕겨내고 그 적에게 붙어 반격한다(탄환은 쏜 적에게 되돌아간다) | 밤탱이 만들기: 마구 두들기다 날려 버린다 | 땅 울리기: 뛰어올라 땅을 내리쳐 둘레의 적을 띄운다 |
| 속눈썹 쌍단검 | 가장 빠른 5연속 베기, 등 뒤에서 치면 1.5배. 돌진하면 뚫고 지나가며 벤다 | 눈 깜짝할 새: 적들의 등 뒤로 순간이동하며 다섯 번 벤다 | 돌아오는 칼날: 사방으로 던진 단검이 되돌아오며 한 번 더 벤다 |

땅에서는 멈춰 서서 공격하고(지팡이만 걸으면서 쏜다), 공중에서는 움직이면서 공격한다(망치는 바로 내리꽂는다).

시험용 키(편집기에서 실행했을 때만): [ · ] 앞뒤 무기로 바꾸기, F1~F5 처음 다섯 무기, F6 금화 +100, F7 지금 무리 정리, F8 강화, F9 체력·물약, F10 무기 시험장으로, F11 눈구슬 +50

## 무기 시험장

준비 장소의 문(또는 F10)으로 들어가거나 `godot --path game -- 방=lab`으로 바로 시작한다. 때려도 쓰러지지 않는 적(한 마리, 여러 마리, 방패, 공중), 구덩이, 되살아나는 적이 있고 니유는 쓰러지지 않는다.
왼쪽 위 판에 지금 동작의 프레임(빨강 맞는 순간, 초록 다음 동작으로 잇는 때, 연두 망치를 돌진으로 끊을 수 있는 때)과 피해가 나온다.
숫자 키: 1 판정 범위, 2 느리게 보기(100 → 50 → 20%), 3 스킬·돌진 대기 없음, 4 적이 공격함, 5 되살아나는 적 바꾸기. 코드는 `rooms/lab.gd`, 배치는 `rooms/maps.gd`의 `lab`, 확인은 `test/lab_check.gd`.

## 고친 뒤 다시 만들기 (프로젝트 맨 위 폴더에서)

| 고친 것 | 실행할 것 |
| --- | --- |
| 니유 그림·동작 (`art/neeyu`) | `python art/_tools/build.py art/neeyu` → `python art/_tools/export_godot.py art/neeyu game` → `godot --headless --path game --import` → `godot --headless --path game -s tools/build_unit.gd -- neeyu` |
| 무기별 동작 보기 (`무기별_동작.html`) | 위를 마친 뒤 `python art/_tools/weapons_page.py` |
| 몹·보스 그림·동작 (`art/mobs/mobs.js`, `captains.js`, `bosses.js`) | `python art/mobs/export_godot.py game` |
| 땅·배경·소품 (`art/world`) | `python art/world/tiles.py game`, `python art/world/props.py game` |
| 두루마리 이야기 그림 (`art/story/scroll.py`) | `python art/story/scroll.py game` (장면 하나만은 뒤에 번호 1~10, 7은 노멀을 깬 뒤에, 8~10은 엔딩에 나온다. folk는 준비 장소의 마을 눈까리) → `godot --headless --path game --import`. 글귀는 `story/prologue.gd`의 `TALE`, 확인은 `test/tale_check.gd` |
| 두루마리 제목 글자 (`art/story/title.py`) | `python art/story/title.py game` → `godot --headless --path game --import`. 획마다 지나는 점과 굵기, 쓰는 차례가 적혀 있고, 나타나는 연출은 `story/prologue.gd`의 `_write_logo` |
| 무기 아이콘·투사체 (`art/world/gear.py`) | `python art/world/gear.py game` |
| 강화 단계별 무기 +1~+6 (`art/neeyu/gear_tiers.py`) | `python art/neeyu/gear_tiers.py game` → `godot --headless --path game --import`. 단계의 빛깔은 `player/weapons.gd`의 `GLOW`, 입히는 곳은 `units/common/unit_rig.gd`의 `dress`. 모습은 `test/gear_check.gd`, 창 길 폭발은 `test/blast_check.gd`, 프레임 속도는 `test/fps_check.gd`로 본다 |
| 방 구성·함정 자리 (`game/rooms/maps.gd`) | `godot --headless --path game -s tools/build_rooms.gd` (편집기에서 직접 고친 방 장면은 덮어쓴다) |

숫자를 고치는 곳: 무기 피해·범위·재사용 시간·값은 `player/weapons.gd`, 투사체와 스킬은 `player/player.gd`의 `_cast`, 몹은 `mobs/mob.gd`의 `DATA`, 군단장·보스의 체력과 공격 순서는 `mobs/boss.gd`(움직임은 `captain.gd`, `beast.gd`, `keeper.gd`, `king.gd`), 바닥 예고는 `world/danger.gd`·`flood.gd`, 함정은 `world/trap.gd`, 변종은 `mobs/mob.gd`의 `TRAITS`와 `rooms/room.gd`의 `VARIANT`, 영구 성장은 `core/growth.gd`, 이야기는 `core/story.gd`, 장마다 커지는 몹 체력·피해와 방 순서는 `core/game.gd`(`mob_hp`, `harm`, `FLOW`, `POOL`).
타격감: 무기마다 멈추는 시간·흔들림은 `player/weapons.gd`의 `hits`, 적의 떨림·날아감·벽 충돌은 `mobs/mob.gd`의 `hit`·`_hit_wall`, 카메라 밀림은 `core/main.gd`의 `kick`, 소리는 `core/game.gd`의 `hit_sound`(소리 파일은 `python art/sound/make.py game`). 화면 속도(`Engine.time_scale`)는 `core/game.gd`의 `_process`에서만 바꾼다. 다른 곳에서 바꾸면 멈춤이 한 프레임 만에 풀린다(`test/stop_check.gd`로 확인).
크기와 돌진: 니유 크기는 `player/player.gd`의 `SIZE`(몸 판정은 `BODY`와 `player.tscn`), 돌진은 `DASH_SPEED`·`DASH_TIME`(`test/dash_check.gd`가 거리와 무적을 잰다). 창 3타는 `STAB_SPEED`, 창 스킬은 `RUSH`(거리)·`RUSH_FRAMES`(지나가는 프레임 수)이고, 지나온 길에 있던 적도 모두 맞는다(`test/rush_check.gd`). 활을 당기는 시간은 `weapons.gd`의 `charge`, 걷는 속도와 보통 화살로 치는 한계는 `CHARGE_SPEED`·`CHARGE_MIN`, 화살의 세기는 `_cast`의 `_power`(`test/bow_check.gd`). 망치 돌진은 짧은 대신 들이받아 친다: 빠르기와 시간은 `weapons.gd`의 `dash`, 판정은 `hits`의 `dash`. 망치는 다 내려찍은 뒤(`hit_off`)부터 돌진으로 후딜을 끊을 수 있다(`test/hammer_check.gd`). 구덩이에 빠지면 `rooms/room.gd`의 `firm`이 참이던 마지막 자리로 나온다(`test/pit_check.gd -- f6`). 근접 공격 범위는 `player/weapons.gd`의 `hits`에 픽셀로 적혀 있어 `SIZE`를 바꿔도 그대로다. 그 대신 무기 그림이 범위와 맞도록 `art/neeyu/rig.js`의 `GEAR_SIZE`와 `draw_parts.py`의 `GROW`를 함께 고친다.
눈총·권갑·쌍단검: 눈총은 `player.gd`의 `_shoot`(산탄 수·퍼짐·반동)과 `weapons.gd`의 `clip`(장전 수), 권갑이 띄우는 높이는 `hits.attack4`의 세 번째 값과 `mob.gd`의 `_lofted`, 쌍단검 순간이동은 `_blink_on`, 등 뒤 배율은 `weapons.gd`의 `back`. 확인은 `test/new_check.gd -- 무기=gun`(glove, dagger).
권갑 튕겨내기: `player.gd`의 `_parry`(반격)·`_close_in`(적 앞으로 옮겨 가기)·`_parry_left`(튕겨내는 시간), 반격의 세기는 `weapons.gd`의 `counter`, 되돌아가는 탄환은 `shot.gd`의 `turn_back`, 몹의 비틀거림은 `mob.gd`의 `parried`. 새 공격을 만들면 `player.hurt(피해, x, self)`처럼 때린 몹을 꼭 넘겨야 튕겨낼 수 있다(`test/parry_check.gd -- 묶음=근접`, 탄환·보스·규칙·구덩이).
벽에 막힌 몹이 떨지 않는지는 `test/wall_check.gd`로 본다. 벽은 `is_on_wall`이 아니라 `mob.gd`의 `_walled`로 살핀다.
자동 플레이 확인: `godot --headless --path game --fixed-fps 60 -s test/bot.gd -- 방=camp 무기=spear 초=2400 한도=500 무적`
한 판 전체는 `test/bot.gd -- 방=camp 피하기 죽으면끝 성장=0.5`(성장은 영구 성장을 얼마나 했는지 0~1), 군단장·보스는 `test/boss_check.gd -- 묶음=knight [피하기] [하드]`, 교체·물약·성장 규칙은 `test/swap_check.gd -- 묶음=무기`(규칙, 성장), 방 전체 모습은 `test/room_shot.gd -- 맵=f1+f2 폴더=…`로 본다.
