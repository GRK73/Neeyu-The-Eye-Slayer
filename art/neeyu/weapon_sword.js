// 기본 검. 검은 wpn 뼈(가까운 손)에 붙고, 여기 적은 동작만 맨손과 다르다.
// 평소에는 팔꿈치를 굽혀 손을 몸 앞에 두고 칼끝을 앞으로 겨눈다. 모든 공격은 이 자세에서 시작해 이 자세로 돌아온다.
// weapon = 칼끝이 향하는 각도(0 앞 · 90 위 · 180 뒤 · -90 아래, 팔처럼 이어서 적는다), wscale = 검 길이(1보다 작으면 화면 안쪽으로 돌아가는 순간)
addWeapon("sword",{name:"기본 검",gear:["sword","fist","fx_sword"],blade:372,   // blade: 손에서 칼끝까지
  poses:{stand:{arm_n:[-108,-38],weapon:16},guard:{arm_n:[-108,-30],weapon:24},air:{arm_n:[-95,-20],weapon:34}},
  // 이동 동작은 몸과 다리를 그대로 쓰고 검을 든 팔만 바꾼다
  carry:{idle(q,p){const l=.5-.5*cyc(p,.12);q.arm_n=[-108-2*l,-38-4*l];q.weapon=16-3*l;}, run(q,p){const s=cyc(p,.02),l=cyc(p,.09),b=cyc(p,.5,2);q.arm_n=[-114-18*s,-38-16*l];q.weapon=20-7*cyc(p,.14)+3*b;}},
  keys:{
    dash:{3:{arm_n:[-118,-52],weapon:8},6:{arm_n:[-104,-34],weapon:-2},16:{weapon:1},20:{arm_n:[-114,-42],weapon:20}},
    jump:{4:{arm_n:[-114,-48],weapon:6},8:{arm_n:[-98,-26],weapon:36}},
    fall:{0:{arm_n:[-76,-10],weapon:40},8:{arm_n:[-71,-4],weapon:46},16:{arm_n:[-74,-8],weapon:42}},
    land:{0:{arm_n:[-104,-34],weapon:28},3:{arm_n:[-118,-56],weapon:6},10:{arm_n:[-108,-30],weapon:24}},
    hurt:{0:{arm_n:[-90,-8],weapon:38},3:{arm_n:[-72,8],weapon:50},12:{arm_n:[-110,-42],weapon:12},18:{arm_n:[-108,-30],weapon:24}},
    down:{0:{arm_n:[-90,-10],weapon:38},10:{arm_n:[-80,-10],weapon:18},22:{arm_n:[-112,-98],weapon:-82},30:{arm_n:[-108,-92],weapon:-76},38:{arm_n:[-114,-99],weapon:-84},46:{arm_n:[-114,-99],weapon:-84}},
  },
  combo:["attack1","attack2","attack3"],
  moves:{
attack1:{name:"검 1 · 내려베기",length:30,events:{hit_on:6,hit_off:10,cancel:14},fx:[{name:"trail",f:6,to:8,life:8}],keys:[
  {f:0},{f:3,ease:"out",hip:[-30,-38],lean:-10,chest:-18,head:-4,arm_n:[124,138],sh_n:[-4,2],weapon:164,arm_f:[-14,26],foot_f:[66,12,14]},
  {f:4,ease:"in",hip:[-34,-40],lean:-13,chest:-22,arm_n:[120,144],weapon:170},
  {f:6,ease:"linear",hip:[34,-46],lean:18,chest:26,head:6,arm_n:[14,2],sh_n:[8,-24],reach:1.27,weapon:8,wscale:1.1,arm_f:[-128,-104],foot_f:[136,0,0],foot_n:[-106,4,-20],face:"shout",turn:1},
  {f:8,ease:"over",hip:[50,-58],lean:26,chest:37,head:10,arm_n:[-22,-28],sh_n:[8,-22],reach:1.2,weapon:-26,wscale:1.04,arm_f:[-164,-190],squash:[1.06,.95]},
  {f:12,ease:"linear",arm_n:[-25,-31],reach:1.12,weapon:-29,wscale:1,squash:[1,1]},{f:18,ease:"inout",face:"normal",hip:[45,-54],lean:23,chest:33},
  {f:30,use:"guard",sh_n:[0,0],reach:1}]},
attack2:{name:"검 2 · 올려베기",length:30,events:{hit_on:6,hit_off:10,cancel:14},fx:[{name:"trail",f:6,to:8,life:8,dir:1}],keys:[
  {f:0,hip:[45,-54],lean:23,chest:33,head:10,arm_n:[-25,-31],sh_n:[8,-22],reach:1.12,weapon:-29,arm_f:[-164,-190],foot_f:[136,0,0],foot_n:[-106,4,-20],turn:1},
  {f:2,ease:"linear",hip:[22,-66],lean:27,chest:40,head:13,arm_n:[-70,-80],sh_n:[4,-10],reach:1,weapon:-102,wscale:.28,arm_f:[-120,-110]},
  {f:4,ease:"in",hip:[10,-72],lean:29,chest:43,head:15,arm_n:[-102,-128],sh_n:[0,0],weapon:-172,wscale:.9,arm_f:[-70,-30],foot_n:[-98,0,0]},
  {f:5,ease:"linear",arm_n:[-70,-76],sh_n:[4,-12],weapon:-92,wscale:.34},
  {f:6,ease:"linear",hip:[42,-30],lean:8,chest:8,head:2,arm_n:[-6,-14],sh_n:[8,-24],reach:1.25,weapon:-14,wscale:1.1,arm_f:[-140,-150],foot_n:[-86,0,-18],face:"shout"},
  {f:8,ease:"over",body:[0,16],hip:[36,-4],lean:-10,chest:-16,head:-10,arm_n:[10,16],sh_n:[8,-22],reach:1.2,weapon:46,arm_f:[-160,-176],foot_n:[-84,14,-46],foot_f:[98,0,0],squash:[.96,1.07]},
  {f:12,ease:"linear",arm_n:[14,22],reach:1.12,weapon:64,wscale:1},{f:14},
  {f:18,ease:"inout",face:"normal",body:[0,0],hip:[24,-20],lean:-7,chest:-12,squash:[1,1],foot_n:[-86,0,-18]},
  {f:30,use:"guard",sh_n:[0,0],reach:1}]},
attack3:{name:"검 3 · 회전 내려찍기",length:56,events:{takeoff:5,hit_on:13,hit_off:24,slam:24,cancel:38},fx:[{name:"trail",f:12,to:16,life:7},{name:"trail",f:23,to:24,life:9},{name:"slam",f:24,life:13,at:[330,0],scale:[1.15,1.15]}],keys:[
  {f:0,body:[0,16],hip:[36,-4],lean:-10,chest:-16,head:-10,arm_n:[14,22],sh_n:[8,-22],reach:1.12,weapon:64,arm_f:[-160,-176],foot_n:[-84,14,-46],foot_f:[98,0,0],squash:[.96,1.07],turn:1},
  {f:5,ease:"snap",body:[0,0],hip:[-8,-70],lean:24,chest:34,head:14,arm_n:[110,122],sh_n:[0,2],reach:1,weapon:158,arm_f:[-110,-66],foot_n:[-100,0,0],foot_f:[88,0,0],squash:[1.16,.84]},
  {f:10,ease:"in",body:[10,210],spin:-14,hip:[0,0],lean:-10,chest:-18,head:-10,arm_n:[120,134],weapon:164,arm_f:[60,94],foot_n:[-56,16,-56],foot_f:[40,70,-20],squash:[1,1],stretch:[.92,1.12],face:"shout"},
  {f:15,ease:"linear",body:[25,325],spin:170,lean:22,chest:32,head:20,arm_n:[22,10],sh_n:[8,-22],reach:1.2,weapon:8,wscale:1.08,arm_f:[-60,10],foot_n:[-40,84,-40],foot_f:[48,96,-20],stretch:[1,1]},
  {f:20,ease:"in",body:[42,250],spin:340,lean:-6,chest:-14,head:-6,arm_n:[102,116],sh_n:[0,2],weapon:148,arm_f:[104,122],reach:1,foot_n:[-74,50,-50],foot_f:[70,66,0]},
  {f:24,ease:"over",body:[56,0],spin:360,hip:[28,-74],lean:33,chest:47,head:18,arm_n:[-28,-32],sh_n:[8,-26],weapon:-20,wscale:1.08,arm_f:[-164,-196],reach:1.22,foot_n:[-112,0,-18],foot_f:[134,0,0],squash:[1.22,.78]},
  {f:30,ease:"linear",squash:[1,1],reach:1.12,wscale:1,hip:[28,-68]},{f:40,ease:"inout",face:"normal",hip:[26,-64],lean:30,chest:43},
  {f:56,use:"guard",body:[0,0],sh_n:[0,0],reach:1}]},
air_attack:{name:"검 공중 베기",length:28,base:"air",events:{hit_on:6,hit_off:11,cancel:16},fx:[{name:"trail",f:6,to:9,life:8}],keys:[
  {f:0},{f:4,ease:"in",spin:-16,lean:-12,chest:-22,head:-8,arm_n:[122,140],sh_n:[-4,2],weapon:166,arm_f:[20,60],foot_n:[-66,46,-64],foot_f:[60,74,10],face:"shout"},
  {f:6,ease:"linear",spin:10,lean:16,chest:24,head:8,arm_n:[14,2],sh_n:[8,-24],reach:1.27,weapon:4,wscale:1.1,arm_f:[-130,-150]},
  {f:9,ease:"over",spin:26,lean:22,chest:34,head:12,arm_n:[-32,-42],reach:1.12,weapon:-52,arm_f:[-174,-204],foot_n:[-78,38,-56],foot_f:[30,82,-28]},
  {f:16,ease:"inout",face:"normal",spin:24,reach:1.08,wscale:1},{f:28,use:"air",spin:0,sh_n:[0,0],reach:1}]},
skill:{name:"검 스킬 · 초승달",length:46,events:{hit_on:15,hit_off:20,cast:16,cancel:30},fx:[{name:"trail",f:15,to:18,life:10}],keys:[
  {f:0},{f:6,ease:"out",hip:[-34,-62],lean:-6,chest:-22,head:-2,arm_n:[150,168],sh_n:[-6,2],weapon:196,arm_f:[-10,30],foot_f:[70,8,10],foot_n:[-112,0,0],squash:[1.08,.93]},
  {f:13,ease:"in",hip:[-40,-68],lean:-10,chest:-28,arm_n:[146,172],weapon:206},
  {f:15,ease:"linear",hip:[40,-44],lean:20,chest:28,head:6,arm_n:[24,12],sh_n:[8,-24],reach:1.3,weapon:22,wscale:1.12,arm_f:[-140,-120],foot_f:[142,0,0],foot_n:[-124,4,-20],face:"shout",squash:[1,1],turn:1},
  {f:18,ease:"over",hip:[62,-72],lean:30,chest:44,head:12,arm_n:[-26,-34],reach:1.24,weapon:-34,arm_f:[-176,-206],squash:[1.1,.92]},
  {f:28,ease:"inout",hip:[56,-66],reach:1.12,wscale:1,squash:[1,1],face:"normal"},{f:46,use:"guard",sh_n:[0,0],reach:1}]},
swap:{name:"검 교체 · 회오리 베기",length:56,events:{hit_on:8,rehit:14,rehit2:20,rehit3:26,hit_off:29,slam:31,cast:31,cancel:40},fx:[{name:"trail",f:8,to:29,life:26},{name:"slam",f:31,life:13,at:[240,0],scale:[1.2,1.1]}],keys:[
  {f:0},{f:4,ease:"snap",hip:[-10,-78],lean:20,chest:30,head:10,arm_n:[-60,-50],weapon:-60,arm_f:[-110,-70],foot_n:[-104,0,0],foot_f:[92,0,0],squash:[1.16,.85],turn:1},
  {f:8,ease:"linear",body:[6,230],spin:50,hip:[0,0],lean:8,chest:12,head:10,arm_n:[10,4],sh_n:[8,-16],reach:1.24,weapon:4,wscale:1.12,arm_f:[-170,-176],foot_n:[-44,80,-50],foot_f:[44,90,-20],squash:[1,1],face:"shout"},
  {f:18,ease:"linear",body:[14,290],spin:380},{f:28,ease:"in",body:[22,170],spin:690},
  {f:31,ease:"over",body:[26,0],spin:720,hip:[24,-84],lean:32,chest:46,head:18,arm_n:[-30,-34],reach:1.2,weapon:-24,wscale:1.04,arm_f:[-164,-196],foot_n:[-116,0,-18],foot_f:[134,0,0],squash:[1.22,.79]},
  {f:37,ease:"linear",squash:[1,1]},{f:44,ease:"inout",face:"normal",hip:[22,-70],lean:26,chest:38},{f:56,use:"guard",body:[0,0],sh_n:[0,0],reach:1,wscale:1}]},
  }});
