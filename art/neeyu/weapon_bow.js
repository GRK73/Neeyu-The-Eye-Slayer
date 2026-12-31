// 활. 가까운 손으로 활을 내밀고 먼 손으로 당긴다. 무기 각도가 곧 겨누는 방향이고, cast 시각에 게임이 화살을 쏜다
addWeapon("bow",{name:"눈초리 활",gear:["bow","fist","fx_sword"],blade:200,...carryKit([-92,-34],-24,[-70,-20],-10,8),
  combo:["attack1","attack2","attack3"],
  moves:{
attack1:{name:"활 1 · 속사",length:30,events:{cast:9,cancel:16},swap:{bowdx:[[4,9]]},keys:[
  {f:0},{f:4,ease:"out",hip:[-14,-34],lean:-4,chest:-8,head:0,arm_n:[-8,0],sh_n:[30,-12],reach:1.26,weapon:2,arm_f:[-30,0],foot_f:[104,0,0],foot_n:[-106,0,0],turn:1},
  {f:8,ease:"linear",hip:[-20,-36],lean:-6,chest:-12,arm_n:[-2,2],weapon:1,arm_f:[-160,-30]},
  {f:9,ease:"out",hip:[-8,-34],lean:-2,chest:-4,arm_n:[4,8],reach:1.32,weapon:6,arm_f:[-196,-200],face:"shout",squash:[1.03,.98]},
  {f:15,ease:"inout",arm_n:[-6,-2],weapon:0,squash:[1,1],face:"normal"},{f:30,use:"guard",sh_n:[0,0],reach:1}]},
attack2:{name:"활 2 · 이어 쏘기",length:30,events:{cast:8,cancel:15},swap:{bowdx:[[3,8]]},keys:[
  {f:0,hip:[-8,-34],lean:-2,chest:-4,arm_n:[-6,-2],sh_n:[30,-12],reach:1.32,weapon:0,arm_f:[-196,-200],foot_f:[104,0,0],foot_n:[-106,0,0],turn:1},
  {f:3,ease:"out",hip:[6,-54],lean:8,chest:10,head:2,arm_n:[-8,-2],reach:1.26,weapon:0,arm_f:[-40,-10]},{f:7,ease:"linear",hip:[0,-60],lean:4,chest:4,arm_f:[-164,-34],weapon:-1},
  {f:8,ease:"out",hip:[16,-52],lean:10,chest:14,arm_n:[2,6],reach:1.32,weapon:5,arm_f:[-200,-206],face:"shout",squash:[1.04,.97]},
  {f:14,ease:"inout",arm_n:[-6,-2],weapon:0,squash:[1,1],face:"normal"},{f:30,use:"guard",sh_n:[0,0],reach:1}]},
attack3:{name:"활 3 · 세 갈래",length:50,events:{cast:18,cancel:31},swap:{bowdx:[[7,18]]},keys:[
  {f:0,hip:[16,-52],lean:10,chest:14,arm_n:[-6,-2],sh_n:[30,-12],reach:1.32,weapon:0,arm_f:[-200,-206],foot_f:[104,0,0],foot_n:[-106,0,0],turn:1},
  {f:6,ease:"out",hip:[-20,-40],lean:-4,chest:-6,arm_n:[-20,-8],reach:1.26,weapon:-8,arm_f:[-30,0]},{f:13,ease:"linear",hip:[-46,-66],lean:-10,chest:-20,head:2,arm_n:[2,6],weapon:2,arm_f:[-168,-38],foot_f:[108,0,6],foot_n:[-116,0,0],squash:[1.06,.95]},
  {f:17,ease:"in",hip:[-50,-68],arm_f:[-172,-42]},
  {f:18,ease:"snap",hip:[-16,-40],lean:0,chest:2,arm_n:[8,14],reach:1.24,weapon:12,arm_f:[-206,-220],face:"shout",squash:[.97,1.04]},
  {f:30,ease:"inout",hip:[-20,-38],arm_n:[-4,0],reach:1.28,weapon:2,squash:[1,1],face:"normal"},{f:50,use:"guard",sh_n:[0,0],reach:1}]},
air_attack:{name:"활 공중 쏘기",length:28,base:"air",events:{cast:8,cancel:16},swap:{bowdx:[[3,8]]},keys:[
  {f:0},{f:3,ease:"out",spin:-4,lean:-2,chest:-6,arm_n:[-24,-20],sh_n:[30,-12],reach:1.26,weapon:-20,arm_f:[-50,-20]},{f:7,ease:"linear",spin:-6,arm_n:[-22,-18],weapon:-22,arm_f:[-170,-50],foot_n:[-74,50,-60],foot_f:[56,80,0]},
  {f:8,ease:"out",spin:-12,arm_n:[-14,-10],reach:1.32,weapon:-14,arm_f:[-206,-220],face:"shout"},{f:16,ease:"inout",face:"normal"},{f:28,use:"air",spin:0,sh_n:[0,0],reach:1}]},
skill:{name:"활 스킬 · 화살비",length:58,events:{cast:22,cancel:36},swap:{bowdx:[[8,22]]},keys:[
  {f:0},{f:7,ease:"out",hip:[-10,-60],lean:4,chest:2,head:-4,arm_n:[10,24],sh_n:[24,-8],reach:1.26,weapon:36,arm_f:[-20,20],foot_f:[104,0,0],foot_n:[-112,0,0],turn:1},
  {f:15,ease:"linear",hip:[-40,-72],lean:-18,chest:-32,head:-20,arm_n:[34,44],weapon:58,arm_f:[-150,0],squash:[1.08,.93]},{f:21,ease:"in",hip:[-44,-76],arm_f:[-156,-4],weapon:59},
  {f:22,ease:"snap",body:[0,30],hip:[-10,4],lean:-14,chest:-26,arm_n:[44,56],reach:1.34,weapon:66,arm_f:[-176,-140],foot_n:[-84,18,-46],foot_f:[84,18,-20],face:"shout",squash:[.95,1.06]},
  {f:32,ease:"in",body:[0,18]},{f:37,ease:"out",body:[0,0],hip:[-6,-44],lean:2,chest:4,head:0,arm_n:[-20,-4],reach:1.26,weapon:0,foot_n:[-104,0,0],foot_f:[100,0,0],squash:[1.06,.95],face:"normal"},{f:58,use:"guard",sh_n:[0,0],reach:1,squash:[1,1]}]},
swap:{name:"활 교체 · 뒤돌려 쏘기",length:44,events:{cast:9,cast2:16,cast3:23,cancel:29},swap:{bowdx:[[5,9],[12,16],[19,23]]},keys:[
  {f:0},{f:3,ease:"out",hip:[-10,-64],lean:16,chest:16,head:6,arm_n:[-40,-20],sh_n:[20,-10],reach:1.2,weapon:-18,arm_f:[-60,-20],squash:[1.12,.89],turn:1},
  {f:8,ease:"linear",hip:[0,0],spin:-14,lean:-8,chest:-16,head:0,arm_n:[-8,-4],sh_n:[30,-12],reach:1.28,weapon:-4,arm_f:[-164,-34],foot_n:[-40,60,-50],foot_f:[84,70,14],squash:[1,1],stretch:[.96,1.05],face:"shout"},
  {f:9,ease:"out",arm_n:[0,4],reach:1.34,weapon:4,arm_f:[-200,-206]},{f:12,ease:"in",arm_f:[-150,-60]},
  {f:15,ease:"linear",spin:-8,arm_n:[-18,-14],weapon:-14,arm_f:[-168,-40],foot_n:[-60,60,-56],foot_f:[70,84,6]},{f:16,ease:"out",arm_n:[-10,-6],weapon:-8,arm_f:[-202,-208]},{f:19,ease:"in",arm_f:[-150,-60]},
  {f:22,ease:"linear",spin:0,arm_n:[-26,-22],weapon:-22,arm_f:[-170,-44],foot_n:[-84,40,-50],foot_f:[70,60,0]},{f:23,ease:"out",arm_n:[-18,-14],weapon:-16,arm_f:[-204,-212]},
  {f:30,ease:"out",hip:[-10,-50],lean:6,chest:4,arm_n:[-40,-10],reach:1.1,weapon:-10,arm_f:[-120,-60],foot_n:[-104,0,0],foot_f:[96,0,0],stretch:[1,1],squash:[1.08,.93],face:"normal"},{f:44,use:"guard",sh_n:[0,0],reach:1,squash:[1,1]}]},
  }});
