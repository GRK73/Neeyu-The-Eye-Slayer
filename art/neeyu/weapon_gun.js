// 눈총. 허리춤에 들고 있다가 겨누어 쏜다. cast 시각에 게임이 눈알 산탄을 쏘고, 쏜 뒤에는 총이 위로 튀며 몸이 밀린다
addWeapon("gun",{name:"눈총",gear:["gun","fist","fx_sword"],blade:300,...carryKit([-104,-26],10,[-88,-10],22,6),
  combo:["attack1","attack2","attack3"],
  moves:{
attack1:{name:"눈총 1 · 한 발",length:36,events:{cast:5,cancel:19},keys:[
  {f:0},{f:3,ease:"out",hip:[4,-40],lean:8,chest:12,head:4,arm_n:[-22,0],sh_n:[6,-14],reach:1.1,weapon:1,arm_f:[-20,2],reach_f:1.1,foot_f:[112,0,0],foot_n:[-108,0,0],turn:1},
  {f:6,ease:"snap",arm_n:[-20,1]},
  {f:9,ease:"over",hip:[-34,-38],lean:-10,chest:-18,head:-8,arm_n:[26,52],reach:1,weapon:46,arm_f:[30,60],face:"shout",squash:[1.05,.96]},
  {f:18,ease:"inout",hip:[-14,-34],lean:0,chest:0,head:0,arm_n:[-30,6],weapon:14,arm_f:[-30,4],squash:[1,1],face:"normal"},{f:36,use:"guard",sh_n:[0,0],reach:1,reach_f:1}]},
attack2:{name:"눈총 2 · 또 한 발",length:36,events:{cast:5,cancel:19},keys:[
  {f:0,hip:[-14,-34],lean:0,chest:0,arm_n:[-30,6],sh_n:[6,-14],weapon:14,arm_f:[-30,4],reach_f:1.1,foot_f:[112,0,0],foot_n:[-108,0,0],turn:1},
  {f:3,ease:"out",hip:[10,-56],lean:14,chest:20,head:8,arm_n:[-26,-4],reach:1.1,weapon:2,arm_f:[-24,-2]},{f:6,ease:"snap",arm_n:[-24,-3]},
  {f:9,ease:"over",hip:[-36,-50],lean:-8,chest:-20,head:-10,arm_n:[22,48],reach:1,weapon:42,arm_f:[24,54],face:"shout",squash:[1.06,.95]},
  {f:18,ease:"inout",hip:[-20,-44],lean:2,chest:2,head:0,arm_n:[-40,-4],weapon:10,arm_f:[-40,-4],squash:[1,1],face:"normal"},{f:36,use:"guard",sh_n:[0,0],reach:1,reach_f:1}]},
attack3:{name:"눈총 3 · 두 발 한꺼번에",length:56,events:{cast:12,cancel:34},keys:[
  {f:0,hip:[-20,-44],lean:2,chest:2,arm_n:[-40,-4],sh_n:[6,-14],weapon:10,arm_f:[-40,-4],reach_f:1.1,foot_f:[112,0,0],foot_n:[-108,0,0],turn:1},
  {f:7,ease:"out",hip:[16,-72],lean:20,chest:28,head:14,arm_n:[-60,-14],reach:1,weapon:-8,arm_f:[-60,-14],foot_f:[134,0,0],foot_n:[-124,0,0],squash:[1.1,.91]},
  {f:12,ease:"in",hip:[20,-74],arm_n:[-24,-2],reach:1.12,weapon:1,arm_f:[-22,0]},{f:13,ease:"snap"},
  {f:17,ease:"over",body:[-34,34],hip:[-30,-14],lean:-22,chest:-36,head:-18,arm_n:[52,84],reach:1,weapon:82,arm_f:[60,96],foot_f:[96,44,34],foot_n:[-110,10,-24],face:"shout",squash:[1,1],stretch:[.96,1.05]},
  {f:25,ease:"in",body:[-50,0],hip:[-46,-58],lean:4,chest:0,head:4,arm_n:[10,36],weapon:40,arm_f:[0,30],foot_f:[88,0,0],foot_n:[-130,0,0],stretch:[1,1],squash:[1.1,.92]},
  {f:36,ease:"inout",squash:[1,1],face:"normal",body:[-30,0],hip:[-24,-40]},{f:56,use:"guard",body:[0,0],sh_n:[0,0],reach:1,reach_f:1}]},
air_attack:{name:"눈총 공중 · 내려 쏘기",length:28,base:"air",events:{cast:4,cancel:14},keys:[
  {f:0},{f:4,ease:"out",spin:10,lean:14,chest:22,head:14,arm_n:[-70,-52],sh_n:[4,-8],reach:1.08,weapon:-54,arm_f:[-66,-48],reach_f:1.06,foot_n:[-74,52,-60],foot_f:[40,84,-10]},{f:5,ease:"snap"},
  {f:8,ease:"over",spin:-16,lean:-6,chest:-14,head:-4,arm_n:[-20,10],reach:1,weapon:0,arm_f:[-10,20],foot_n:[-54,74,-40],foot_f:[66,96,14],face:"shout",stretch:[.95,1.06]},
  {f:16,ease:"inout",stretch:[1,1],face:"normal"},{f:28,use:"air",spin:0,sh_n:[0,0],reach:1,reach_f:1}]},
reload:{name:"눈총 · 장전",length:34,events:{load:18,cancel:25},keys:[
  {f:0},{f:6,ease:"out",hip:[-4,-44],lean:8,chest:12,head:14,arm_n:[-70,18],weapon:68,arm_f:[-40,-10],turn:1},
  {f:13,ease:"linear",arm_f:[-70,20],hip:[-4,-48]},{f:18,ease:"snap",hip:[0,-58],arm_n:[-78,6],weapon:54,arm_f:[-30,36],squash:[1.06,.95]},
  {f:22,ease:"over",hip:[0,-36],arm_n:[-90,-10],weapon:4,arm_f:[-60,-10],squash:[1,1]},{f:34,use:"guard"}]},
skill:{name:"눈총 스킬 · 눈알 포탄",length:66,events:{cast:23,cancel:46},keys:[
  {f:0},{f:9,ease:"out",hip:[-10,-76],lean:14,chest:20,head:14,arm_n:[-84,-20],weapon:-14,arm_f:[-74,-20],foot_f:[126,0,0],foot_n:[-128,0,0],squash:[1.12,.89],turn:1},
  {f:21,ease:"linear",hip:[-22,-82],lean:10,chest:14,arm_n:[-90,-22],weapon:-8},{f:23,ease:"in",hip:[24,-64],lean:18,chest:24,arm_n:[-18,2],sh_n:[8,-16],reach:1.16,weapon:6,arm_f:[-18,4],reach_f:1.1,squash:[1.04,.97]},{f:24,ease:"snap"},
  {f:29,ease:"over",body:[-60,46],hip:[-40,-6],lean:-28,chest:-44,head:-22,arm_n:[66,98],reach:1,weapon:96,arm_f:[70,110],foot_f:[90,66,46],foot_n:[-118,18,-34],face:"shout",squash:[1,1],stretch:[.94,1.08]},
  {f:38,ease:"in",body:[-90,0],hip:[-50,-66],lean:8,chest:4,head:6,arm_n:[0,30],weapon:34,arm_f:[-20,10],foot_f:[84,0,0],foot_n:[-136,0,0],stretch:[1,1],squash:[1.12,.9]},
  {f:50,ease:"inout",squash:[1,1],face:"normal",body:[-50,0]},{f:66,use:"guard",body:[0,0],sh_n:[0,0],reach:1,reach_f:1}]},
swap:{name:"눈총 교체 · 눈알 난사",length:58,events:{flurry_on:6,flurry_off:38,cancel:44},keys:[
  {f:0},{f:5,ease:"out",hip:[10,-66],lean:12,chest:16,head:8,arm_n:[-40,-20],sh_n:[8,-16],reach:1.12,weapon:-16,arm_f:[-40,-16],reach_f:1.1,foot_f:[128,0,0],foot_n:[-126,0,0],squash:[1.1,.92],face:"shout",turn:1},
  ...[0,1,2,3,4,5,6,7].flatMap(i=>{const u=[-14,-6,4,14,22,10,-2,-10][i];return [{f:6+i*4,ease:"snap",hip:[2,-60],lean:6,chest:4+u*.2,squash:[1,1],arm_n:[u-10,u+12],weapon:u+6,arm_f:[u-10,u+14]},{f:9+i*4,ease:"inout",hip:[14,-62],lean:12,chest:14-u*.3,arm_n:[u-18,u],weapon:u,arm_f:[u-18,u+2]}];}),
  {f:41,ease:"over",hip:[-24,-44],lean:-10,chest:-18,head:-8,arm_n:[30,56],reach:1,weapon:56,arm_f:[30,60]},{f:48,ease:"inout",face:"normal"},{f:58,use:"guard",sh_n:[0,0],reach:1,reach_f:1}]},
  }});
