// 지팡이. 앞에 세워 들고, 휘두를 때마다 눈동자 탄이 나간다(cast 시각에 게임이 쏜다)
addWeapon("staff",{name:"눈망울 지팡이",gear:["staff","fist","fx_sword"],blade:400,...carryKit([-58,2],86,[-56,6],72,6),
  combo:["attack1","attack2","attack3"],
  moves:{
attack1:{name:"지팡이 1 · 내지르기",length:30,events:{cast:7,cancel:15},keys:[
  {f:0},{f:4,ease:"in",hip:[-22,-32],lean:-6,chest:-14,head:-2,arm_n:[-60,60],sh_n:[-4,0],weapon:112,arm_f:[-30,10],foot_f:[70,8,10],turn:1},
  {f:7,ease:"linear",hip:[30,-38],lean:12,chest:18,head:4,arm_n:[-6,2],sh_n:[10,-20],reach:1.18,weapon:12,arm_f:[-140,-130],foot_f:[122,0,0],foot_n:[-104,2,-14],face:"shout"},
  {f:9,ease:"over",hip:[22,-40],arm_n:[4,14],reach:1.1,weapon:24,squash:[1.03,.98]},{f:14,ease:"inout",squash:[1,1],face:"normal"},{f:30,use:"guard",sh_n:[0,0],reach:1}]},
attack2:{name:"지팡이 2 · 바닥 찍기",length:38,events:{cast:11,thud:11,cancel:20},keys:[
  {f:0,hip:[22,-40],lean:12,chest:18,head:4,arm_n:[4,14],sh_n:[10,-20],reach:1.1,weapon:24,arm_f:[-140,-130],foot_f:[122,0,0],foot_n:[-104,2,-14],turn:1},
  {f:7,ease:"in",body:[0,10],hip:[0,-2],lean:-8,chest:-12,head:-8,arm_n:[24,34],sh_n:[4,-6],reach:1.06,weapon:88,arm_f:[20,40],foot_f:[90,4,10],foot_n:[-90,8,-26],squash:[.96,1.05]},
  {f:11,ease:"over",body:[0,0],hip:[10,-58],lean:18,chest:26,head:12,arm_n:[-34,-14],reach:1.12,weapon:90,arm_f:[-60,-30],foot_f:[104,0,0],foot_n:[-100,0,0],squash:[1.12,.88],face:"shout"},
  {f:18,ease:"inout",squash:[1,1]},{f:24,face:"normal"},{f:38,use:"guard",sh_n:[0,0],reach:1}]},
attack3:{name:"지팡이 3 · 돌려 쏘기",length:48,events:{cast:18,cancel:30},fx:[{name:"trail",f:14,to:18,life:8}],keys:[
  {f:0,hip:[10,-58],lean:18,chest:26,head:12,arm_n:[-34,-14],sh_n:[4,-6],reach:1.12,weapon:90,arm_f:[-60,-30],foot_f:[104,0,0],foot_n:[-100,0,0],turn:1},
  {f:7,ease:"linear",hip:[-14,-40],lean:-6,chest:-14,arm_n:[50,70],sh_n:[0,0],reach:1,weapon:240,arm_f:[60,90],foot_f:[78,10,10]},
  {f:14,ease:"in",hip:[-24,-46],lean:-12,chest:-22,arm_n:[84,104],weapon:478,arm_f:[80,110]},
  {f:18,ease:"linear",hip:[44,-50],lean:20,chest:28,head:6,arm_n:[-4,2],sh_n:[12,-22],reach:1.24,weapon:368,arm_f:[-150,-170],foot_f:[140,0,0],foot_n:[-118,6,-22],face:"shout"},
  {f:20,ease:"over",hip:[34,-52],reach:1.16,weapon:372,squash:[1.06,.95]},{f:30,ease:"inout",squash:[1,1],face:"normal"},{f:48,use:"guard",sh_n:[0,0],reach:1}]},
air_attack:{name:"지팡이 공중 쏘기",length:28,base:"air",events:{cast:7,cancel:16},keys:[
  {f:0},{f:4,ease:"in",spin:-10,lean:-6,chest:-14,arm_n:[40,80],sh_n:[-4,0],weapon:120,arm_f:[20,60],face:"shout"},{f:7,ease:"linear",spin:8,lean:12,chest:18,head:6,arm_n:[-24,-16],sh_n:[10,-20],reach:1.18,weapon:-20,arm_f:[-130,-150]},
  {f:10,ease:"over",spin:2,arm_n:[-14,-4],reach:1.08,weapon:-6},{f:16,ease:"inout",face:"normal"},{f:28,use:"air",spin:0,sh_n:[0,0],reach:1}]},
skill:{name:"지팡이 스킬 · 눈동자 비",length:62,events:{cast:18,cast_off:38,cancel:44},keys:[
  {f:0},{f:8,ease:"in",hip:[0,-66],lean:20,chest:28,head:12,arm_n:[-70,-20],weapon:64,arm_f:[-110,-70],squash:[1.12,.89],turn:1},
  {f:16,ease:"over",body:[0,26],hip:[0,6],lean:-8,chest:-14,head:-16,arm_n:[74,84],sh_n:[4,-6],reach:1.12,weapon:88,arm_f:[70,96],foot_n:[-60,20,-46],foot_f:[60,20,-24],squash:[1,1],stretch:[.95,1.07],face:"shout"},
  {f:26,ease:"inout",body:[0,40],weapon:96},{f:38,ease:"in",body:[0,30],weapon:84},{f:44,ease:"out",body:[0,0],hip:[0,-52],lean:14,chest:18,head:6,foot_n:[-96,0,0],foot_f:[84,0,0],stretch:[1,1],squash:[1.08,.93],arm_n:[-20,30],arm_f:[-70,-30],face:"normal",reach:1},
  {f:62,use:"guard",sh_n:[0,0],squash:[1,1]}]},
swap:{name:"지팡이 교체 · 눈 결계",length:48,events:{cast:20,thud:20,cancel:29},keys:[
  {f:0},{f:5,ease:"in",hip:[0,-66],lean:18,chest:24,head:10,arm_n:[-60,-6],weapon:70,arm_f:[-90,-40],squash:[1.1,.91],turn:1},
  {f:10,ease:"linear",body:[0,26],hip:[0,4],lean:-6,chest:-12,head:-10,arm_n:[60,76],sh_n:[4,-4],reach:1.1,weapon:250,arm_f:[60,92],foot_n:[-62,20,-46],foot_f:[60,24,-20],squash:[1,1],stretch:[.95,1.07],face:"shout"},
  {f:16,ease:"linear",body:[0,56],arm_n:[74,86],weapon:440},
  {f:20,ease:"over",body:[0,0],hip:[6,-68],lean:20,chest:28,head:12,arm_n:[-34,-14],reach:1.12,weapon:450,arm_f:[-60,-30],foot_n:[-106,0,0],foot_f:[104,0,0],stretch:[1,1],squash:[1.16,.85]},
  {f:26,ease:"inout",squash:[1,1]},{f:32,face:"normal"},{f:48,use:"guard",sh_n:[0,0],reach:1}]},
  }});
