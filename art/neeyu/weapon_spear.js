// 창. 칼끝보다 멀리 닿고, 찌르기가 중심이다. 무기는 늘 앞을 겨눈다
addWeapon("spear",{name:"눈꼬챙이 창",gear:["spear","fist","fx_sword"],blade:560,...carryKit([-112,-30],8,[-98,-18],20,7),
  combo:["attack1","attack2","attack3"],
  moves:{
attack1:{name:"창 1 · 찌르기",length:30,events:{hit_on:6,hit_off:10,cancel:15,thrust:6},keys:[
  {f:0},{f:4,ease:"linear",hip:[-32,-42],lean:-2,chest:-14,head:0,arm_n:[-176,-60],sh_n:[-8,0],weapon:3,arm_f:[-40,0],foot_f:[64,10,12],turn:1},
  {f:6,ease:"linear",hip:[52,-50],lean:18,chest:24,head:4,arm_n:[-8,2],sh_n:[14,-18],reach:1.26,weapon:1,arm_f:[-150,-160],foot_f:[146,0,0],foot_n:[-122,6,-24],face:"shout"},
  {f:8,ease:"over",hip:[60,-56],lean:22,chest:28,arm_n:[-10,0],reach:1.2,weapon:0,squash:[1.05,.96]},
  {f:13,ease:"inout",reach:1.12,squash:[1,1]},{f:18,ease:"inout",face:"normal",hip:[46,-48],arm_n:[-40,-10]},{f:30,use:"guard",sh_n:[0,0],reach:1}]},
attack2:{name:"창 2 · 두 번 찌르기",length:36,events:{hit_on:5,hit_off:17,rehit:12,thrust:5,thrust2:12,cancel:20},keys:[
  {f:0,hip:[60,-56],lean:22,chest:28,head:4,arm_n:[-10,0],sh_n:[14,-18],reach:1.12,weapon:0,arm_f:[-150,-160],foot_f:[146,0,0],foot_n:[-122,6,-24],turn:1},
  {f:3,ease:"linear",hip:[30,-50],lean:14,chest:10,arm_n:[-160,-46],sh_n:[-4,0],reach:1,weapon:10},
  {f:5,ease:"linear",hip:[60,-44],lean:16,chest:22,arm_n:[2,10],sh_n:[14,-18],reach:1.24,weapon:10,face:"shout"},{f:7,ease:"inout",reach:1.18},
  {f:10,ease:"linear",hip:[36,-58],lean:20,chest:16,arm_n:[-164,-54],sh_n:[-4,0],reach:1,weapon:-6},
  {f:12,ease:"linear",hip:[76,-62],lean:28,chest:34,head:8,arm_n:[-16,-8],sh_n:[14,-20],reach:1.3,weapon:-6,foot_f:[160,0,0],foot_n:[-126,10,-30]},{f:14,ease:"over",reach:1.22,squash:[1.06,.95]},
  {f:20,ease:"inout",reach:1.14,squash:[1,1],face:"normal"},{f:36,use:"guard",sh_n:[0,0],reach:1}]},
attack3:{name:"창 3 · 돌진 찌르기",length:50,events:{hit_on:11,hit_off:21,rehit:16,dash_on:11,dash_off:20,thrust:11,cancel:32},keys:[
  {f:0,hip:[76,-62],lean:28,chest:34,head:8,arm_n:[-16,-8],sh_n:[14,-20],reach:1.14,weapon:-6,arm_f:[-150,-160],foot_f:[160,0,0],foot_n:[-126,10,-30],turn:1},
  {f:5,ease:"out",hip:[-30,-60],lean:2,chest:-12,head:0,arm_n:[-182,-66],sh_n:[-10,0],reach:1,weapon:4,arm_f:[-20,20],foot_f:[70,18,18],foot_n:[-122,0,0],squash:[1.1,.92]},{f:9,ease:"linear",hip:[-42,-66],arm_n:[-188,-72]},
  {f:11,ease:"linear",body:[20,8],hip:[56,-58],lean:30,chest:38,head:14,arm_n:[-6,2],sh_n:[16,-20],reach:1.34,weapon:-1,arm_f:[-164,-184],foot_f:[150,16,8],foot_n:[-136,20,-50],squash:[1,1],stretch:[1.08,.95],face:"shout"},
  {f:20,ease:"over",reach:1.28},{f:24,ease:"inout",body:[10,0],hip:[70,-74],stretch:[1,1],squash:[1.08,.93],foot_f:[168,0,0],foot_n:[-128,8,-26],reach:1.2},
  {f:34,ease:"inout",squash:[1,1],face:"normal"},{f:50,use:"guard",body:[0,0],sh_n:[0,0],reach:1}]},
air_attack:{name:"창 공중 찌르기",length:28,base:"air",events:{hit_on:6,hit_off:13,thrust:6,cancel:16},keys:[
  {f:0},{f:4,ease:"linear",spin:-8,lean:-4,chest:-14,arm_n:[-170,-70],sh_n:[-6,0],weapon:-26,arm_f:[10,50],foot_n:[-66,46,-64],foot_f:[60,74,10],face:"shout"},
  {f:6,ease:"linear",spin:14,lean:18,chest:24,head:6,arm_n:[-26,-20],sh_n:[12,-20],reach:1.26,weapon:-30,arm_f:[-140,-160]},{f:9,ease:"over",spin:18,reach:1.2,foot_n:[-84,40,-56],foot_f:[24,86,-28]},
  {f:16,ease:"inout",face:"normal",reach:1.1},{f:28,use:"air",spin:0,sh_n:[0,0],reach:1}]},
skill:{name:"창 스킬 · 꿰뚫기",length:52,events:{hit_on:13,hit_off:29,dash_on:13,dash_off:29,cancel:38},keys:[
  {f:0},{f:6,ease:"out",hip:[-46,-74],lean:6,chest:4,head:-2,arm_n:[-184,-70],sh_n:[-10,2],weapon:2,arm_f:[-30,0],foot_f:[74,0,0],foot_n:[-128,0,0],squash:[1.12,.9],turn:1},
  {f:11,ease:"linear",hip:[-54,-80],arm_n:[-188,-74]},
  {f:13,ease:"linear",body:[20,14],hip:[40,-60],lean:38,chest:46,head:22,arm_n:[-4,2],sh_n:[16,-18],reach:1.3,weapon:0,arm_f:[-176,-190],foot_f:[70,34,-10],foot_n:[-150,40,-74],squash:[1,1],stretch:[1.1,.94],face:"shout"},
  {f:28,ease:"inout",hip:[44,-62],reach:1.26},
  {f:32,ease:"over",body:[0,0],hip:[10,-66],lean:8,chest:10,head:0,foot_f:[130,0,0],foot_n:[-104,0,0],stretch:[1,1],squash:[1.08,.93],reach:1.1},
  {f:40,face:"normal",squash:[1,1]},{f:52,use:"guard",sh_n:[0,0],reach:1}]},
swap:{name:"창 교체 · 창 숲",length:50,events:{hit_on:12,hit_off:17,thud:12,cast:13,cancel:28},keys:[
  {f:0},{f:8,ease:"out",body:[0,70],hip:[0,6],lean:-12,chest:-22,head:-10,arm_n:[66,92],sh_n:[-2,4],reach:1.12,weapon:-22,arm_f:[60,96],foot_n:[-66,30,-56],foot_f:[60,50,-10],stretch:[.94,1.08],face:"shout",turn:1},
  {f:10,ease:"linear",body:[6,76],arm_n:[72,100],weapon:-26},
  {f:12,ease:"linear",body:[14,0],hip:[40,-92],lean:32,chest:46,head:18,arm_n:[-24,-20],sh_n:[12,-24],reach:1.2,weapon:-24,arm_f:[-60,-40],foot_n:[-122,0,-14],foot_f:[140,0,0],stretch:[1,1],squash:[1.2,.8]},
  {f:16,ease:"over",squash:[1,1],weapon:-23},{f:28,ease:"inout",face:"normal"},{f:50,use:"guard",body:[0,0],sh_n:[0,0],reach:1}]},
  }});
