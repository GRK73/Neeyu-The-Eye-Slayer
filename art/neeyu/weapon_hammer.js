// 망치. 뒤로 끌고 다니다가 머리 위로 넘겨 내려친다. 무기 각도 189 = 뒤로 살짝 늘어뜨림(더 내리면 머리가 땅에 묻힌다). 느리지만 크게 날린다
addWeapon("hammer",{name:"왕눈 망치",gear:["hammer","fist","fx_sword"],blade:410,...carryKit([-134,-168],189,[-150,-165],186,3),
  combo:["attack1","attack2","attack3"],
  moves:{
dash:{name:"망치 돌진 · 들이받기",length:30,events:{dash_start:3,dash_end:17,cancel:20},keys:[
  {f:0},{f:3,ease:"snap",hip:[-10,-50],lean:20,chest:22,head:6,arm_n:[-70,-40],sh_n:[4,-10],weapon:70,arm_f:[-60,-30],foot_n:[-92,0,-22],foot_f:[74,0,0],squash:[1.1,.9],face:"shout"},
  {f:6,ease:"linear",hip:[40,-46],body:[0,6],lean:34,chest:44,head:16,arm_n:[-16,-8],sh_n:[12,-20],reach:1.16,weapon:16,arm_f:[-150,-170],foot_n:[-128,30,-66],foot_f:[84,18,4],squash:[1,1],stretch:[1.08,.95],turn:1},
  {f:16,ease:"inout",hip:[44,-50],lean:36,chest:46,head:18,weapon:18,foot_n:[-122,24,-62],foot_f:[90,12,6]},
  {f:20,ease:"over",body:[0,0],hip:[10,-56],lean:14,chest:18,head:4,arm_n:[-20,-2],reach:1.06,weapon:34,arm_f:[-40,10],foot_n:[-98,0,-6],foot_f:[112,0,0],stretch:[1,1],squash:[1.08,.93]},
  {f:30,use:"guard",sh_n:[0,0],reach:1,face:"normal",squash:[1,1]}]},
attack1:{name:"망치 1 · 묵직하게 찍기",length:58,events:{hit_on:15,contact:17,hit_off:21,thud:18,cancel:38},fx:[{name:"trail",f:15,to:18,life:9}],keys:[
  {f:0},{f:9,ease:"out",hip:[-36,-30],lean:-14,chest:-26,head:-6,arm_n:[112,128],sh_n:[-4,2],weapon:166,arm_f:[96,112],foot_f:[66,18,16],turn:1},
  {f:14,ease:"in",hip:[-40,-32],lean:-17,chest:-31,arm_n:[114,136],weapon:180},
  {f:18,ease:"over",hip:[48,-94],lean:36,chest:53,head:20,arm_n:[-28,-26],sh_n:[8,-26],reach:1.2,weapon:-12,arm_f:[-70,-50],foot_f:[138,0,0],foot_n:[-106,4,-20],face:"shout",squash:[1.18,.82]},
  {f:22,ease:"out",hip:[46,-84],arm_n:[-18,-12],weapon:4,squash:[.98,1.03]},{f:27,ease:"linear",hip:[46,-88],arm_n:[-28,-26],weapon:-12,squash:[1,1]},
  {f:40,ease:"inout",face:"normal"},{f:44,ease:"linear",weapon:-34,wscale:.5,arm_n:[-42,-42],hip:[30,-70],lean:27,chest:40},{f:49,ease:"inout",body:[0,0],weapon:-84,wscale:.42,arm_n:[-64,-70],hip:[8,-40],lean:14,chest:20},{f:54,ease:"linear",weapon:-142,wscale:.46,arm_n:[-104,-122],hip:[4,-33],lean:10,chest:14},{f:58,use:"guard",sh_n:[0,0],reach:1,wscale:1}]},
attack2:{name:"망치 2 · 깡충 내려찍기",length:60,events:{hit_on:19,contact:21,hit_off:25,thud:22,cancel:41},fx:[{name:"trail",f:20,to:22,life:9}],keys:[
  {f:0,hip:[46,-88],lean:36,chest:53,head:20,arm_n:[-28,-26],sh_n:[8,-26],reach:1.2,weapon:-12,arm_f:[-70,-50],foot_f:[138,0,0],foot_n:[-106,4,-20],turn:1},
  {f:7,ease:"snap",hip:[10,-84],lean:18,chest:22,head:8,arm_n:[70,84],reach:1,weapon:96,arm_f:[60,80],foot_f:[96,0,0],foot_n:[-96,0,0],squash:[1.14,.87]},
  {f:14,ease:"inout",body:[24,120],hip:[0,4],lean:-10,chest:-24,head:-10,arm_n:[104,116],sh_n:[-4,2],weapon:128,arm_f:[92,106],foot_f:[70,40,-10],foot_n:[-50,34,-60],squash:[1,1],stretch:[.93,1.1],face:"shout"},
  {f:18,ease:"in",body:[40,130],arm_n:[112,128],weapon:150},
  {f:22,ease:"over",body:[54,0],hip:[20,-90],lean:36,chest:52,head:20,arm_n:[-26,-24],sh_n:[8,-26],reach:1.18,weapon:-10,arm_f:[-60,-46],foot_f:[118,0,0],foot_n:[-104,0,-10],stretch:[1,1],squash:[1.2,.8]},
  {f:26,ease:"out",arm_n:[-14,-8],weapon:10,squash:[.98,1.03]},{f:31,ease:"linear",arm_n:[-27,-25],weapon:-11,squash:[1,1]},{f:42,face:"normal"},
  {f:46,ease:"linear",weapon:-34,wscale:.5,arm_n:[-42,-42],hip:[30,-70],lean:27,chest:40},{f:51,ease:"inout",body:[20,0],weapon:-84,wscale:.42,arm_n:[-64,-70],hip:[8,-40],lean:14,chest:20},{f:56,ease:"linear",weapon:-142,wscale:.46,arm_n:[-104,-122],hip:[4,-33],lean:10,chest:14},{f:60,use:"guard",body:[0,0],sh_n:[0,0],reach:1,wscale:1}]},
attack3:{name:"망치 3 · 감아 찍기",length:88,events:{hit_on:33,contact:35,hit_off:39,slam:36,cancel:62},fx:[{name:"trail",f:33,to:36,life:10},{name:"slam",f:36,life:14,at:[380,0],scale:[1.7,1.6]}],keys:[
  {f:0,body:[54,0],hip:[20,-84],lean:36,chest:52,head:20,arm_n:[-27,-25],sh_n:[8,-26],reach:1.18,weapon:-11,arm_f:[-60,-46],foot_f:[118,0,0],foot_n:[-104,0,-10],turn:1},
  {f:6,ease:"linear",hip:[4,-40],lean:2,chest:2,head:-4,arm_n:[70,84],sh_n:[0,0],reach:1.08,weapon:100,arm_f:[-90,-80]},
  {f:11,ease:"linear",hip:[-24,-46],lean:-6,chest:-12,arm_n:[170,186],weapon:200},{f:15,ease:"linear",hip:[-6,-52],lean:10,chest:10,arm_n:[262,268],weapon:274,wscale:.4,arm_f:[-120,-120]},
  {f:19,ease:"linear",hip:[18,-44],lean:4,chest:2,arm_n:[350,364],weapon:380,wscale:1},
  {f:24,ease:"out",hip:[-20,-26],lean:-14,chest:-26,head:-8,arm_n:[464,482],sh_n:[-4,2],reach:1,weapon:500,arm_f:[96,112],foot_f:[84,40,24],face:"shout"},
  {f:32,ease:"in",hip:[-46,-24],lean:-22,chest:-38,head:-10,arm_n:[474,498],weapon:548,foot_f:[80,54,30],squash:[.96,1.05]},
  {f:36,ease:"over",body:[70,0],hip:[34,-104],lean:40,chest:58,head:24,arm_n:[332,334],sh_n:[8,-28],reach:1.24,weapon:350,arm_f:[-70,-50],foot_f:[146,0,0],foot_n:[-116,6,-24],squash:[1.3,.72]},
  {f:42,ease:"out",hip:[32,-92],arm_n:[346,352],weapon:372,squash:[.97,1.04]},{f:48,ease:"linear",hip:[32,-98],arm_n:[332,334],weapon:349,squash:[1,1]},{f:64,ease:"inout",face:"normal"},
  {f:72,ease:"linear",weapon:326,wscale:.5,arm_n:[318,318],hip:[30,-70],lean:27,chest:40},{f:77,ease:"inout",body:[30,0],weapon:276,wscale:.42,arm_n:[296,290],hip:[8,-40],lean:14,chest:20},{f:83,ease:"linear",weapon:218,wscale:.46,arm_n:[256,238],hip:[4,-33],lean:10,chest:14},{f:88,use:"guard",body:[0,0],sh_n:[0,0],reach:1,wscale:1}]},
// 공중에서 치켜들자마자 곧장 떨어진다. dive부터 게임이 아래로 내리꽂고, 땅에 닿는 순간 air_slam으로 바뀐다
air_attack:{name:"망치 공중 · 내리꽂기",length:90,base:"air",events:{hit_on:6,hit_off:88,dive:6,cancel:88},keys:[
  {f:0,ease:"out"},{f:5,ease:"in",spin:-14,lean:-14,chest:-28,head:-10,arm_n:[-242,-222],sh_n:[-4,2],weapon:176,arm_f:[108,128],foot_n:[-56,40,-60],foot_f:[44,84,-10],face:"shout",stretch:[.95,1.07]},
  {f:9,ease:"linear",spin:16,lean:16,chest:20,head:14,arm_n:[-268,-258],weapon:112,arm_f:[70,96],foot_n:[-96,70,-80],foot_f:[-10,96,-40],stretch:[.9,1.14]},
  {f:88},{f:90,use:"air",spin:0,sh_n:[0,0],reach:1,stretch:[1,1]}]},
air_slam:{name:"망치 공중 · 착지 내려찍기",length:44,events:{hit_on:2,hit_off:5,crash:2,cancel:26},fx:[{name:"trail",f:0,to:2,life:10},{name:"slam",f:2,life:16,at:[370,0],scale:[1.9,1.8]}],keys:[
  {f:0,ease:"linear",hip:[12,-52],lean:12,chest:8,head:0,arm_n:[60,72],sh_n:[2,-10],reach:1.1,weapon:80,arm_f:[40,60],foot_n:[-112,0,-8],foot_f:[118,0,0],face:"shout",turn:1},
  {f:2,ease:"over",hip:[24,-102],lean:38,chest:56,head:22,arm_n:[-28,-26],sh_n:[8,-26],reach:1.2,weapon:-10,arm_f:[-80,-60],foot_n:[-124,0,-18],foot_f:[144,0,0],squash:[1.36,.66]},
  {f:7,ease:"out",hip:[24,-84],arm_n:[-19,-13],weapon:3,squash:[.97,1.04]},{f:12,ease:"linear",hip:[24,-90],arm_n:[-28,-26],weapon:-10,squash:[1,1]},
  {f:25,ease:"inout",face:"normal",hip:[20,-80],lean:30,chest:44},{f:30,ease:"linear",weapon:-34,wscale:.5,arm_n:[-42,-42],hip:[30,-70],lean:27,chest:40},{f:35,ease:"inout",weapon:-84,wscale:.42,arm_n:[-64,-70],hip:[8,-40],lean:14,chest:20},
  {f:40,ease:"linear",weapon:-142,wscale:.46,arm_n:[-104,-122],hip:[4,-33],lean:10,chest:14},{f:44,use:"guard",sh_n:[0,0],reach:1,wscale:1}]},
skill:{name:"망치 스킬 · 눈사태",length:74,events:{takeoff:10,hit_on:28,contact:31,hit_off:33,slam:32,cast:32,cancel:54},fx:[{name:"trail",f:29,to:32,life:10},{name:"slam",f:32,life:16,at:[370,0],scale:[2,1.9]}],keys:[
  {f:0},{f:10,ease:"snap",hip:[-20,-96],lean:24,chest:34,head:12,arm_n:[-140,-130],weapon:200,arm_f:[-120,-80],foot_n:[-112,0,0],foot_f:[90,0,0],squash:[1.24,.78],turn:1},
  {f:18,ease:"out",body:[20,360],hip:[0,4],lean:-10,chest:-20,head:-12,arm_n:[100,112],sh_n:[-4,2],weapon:150,arm_f:[96,112],foot_n:[-50,30,-60],foot_f:[36,76,-20],squash:[1,1],stretch:[.9,1.14],face:"shout"},
  {f:27,ease:"in",body:[40,430],spin:-22,lean:-16,chest:-32,arm_n:[118,138],weapon:180,arm_f:[110,130],stretch:[1,1]},
  {f:32,ease:"over",body:[60,0],spin:0,hip:[24,-100],lean:38,chest:56,head:22,arm_n:[-28,-26],sh_n:[8,-26],weapon:-10,arm_f:[-80,-60],reach:1.2,foot_n:[-124,0,-18],foot_f:[144,0,0],squash:[1.34,.68]},
  {f:40,ease:"linear",squash:[1,1],hip:[24,-90]},{f:56,ease:"inout",face:"normal",hip:[20,-78],lean:30,chest:44},{f:60,ease:"linear",weapon:-34,wscale:.5,arm_n:[-42,-42],hip:[30,-70],lean:27,chest:40},{f:65,ease:"inout",weapon:-84,wscale:.42,arm_n:[-64,-70],hip:[8,-40],lean:14,chest:20},{f:70,ease:"linear",weapon:-142,wscale:.46,arm_n:[-104,-122],hip:[4,-33],lean:10,chest:14},{f:74,use:"guard",body:[0,0],sh_n:[0,0],reach:1,wscale:1}]},
swap:{name:"망치 교체 · 눈알 홈런",length:60,events:{hit_on:12,contact:13,hit_off:19,cast:14,cancel:36},fx:[{name:"trail",f:12,to:17,life:10,dir:1}],keys:[
  {f:0},{f:9,ease:"out",hip:[-46,-68],lean:10,chest:-6,head:4,arm_n:[-160,-184],weapon:180,arm_f:[-140,-160],foot_f:[70,14,14],foot_n:[-118,0,0],squash:[1.1,.92],turn:1},
  {f:12,ease:"linear",hip:[4,-72],lean:18,chest:20,arm_n:[-86,-84],sh_n:[6,-16],reach:1.1,weapon:276,wscale:.55,arm_f:[-90,-80],foot_f:[118,0,0],squash:[1,1],face:"shout"},
  {f:14,ease:"linear",hip:[46,-46],lean:10,chest:12,arm_n:[-4,4],reach:1.22,weapon:360,wscale:1.06,arm_f:[-40,0]},
  {f:17,ease:"over",body:[8,30],hip:[42,0],lean:-14,chest:-28,head:-14,arm_n:[66,88],sh_n:[4,2],weapon:446,arm_f:[50,90],foot_n:[-84,14,-44],foot_f:[110,8,-6],stretch:[.94,1.09]},
  {f:22,ease:"inout",body:[4,0],hip:[24,-34],arm_n:[78,104],weapon:470,stretch:[1,1],squash:[1.06,.95],foot_n:[-90,0,-10],foot_f:[112,0,0]},{f:36,ease:"inout",hip:[4,-34],lean:-8,chest:-16,head:-4,squash:[1,1],reach:1,wscale:1,face:"normal"},{f:60,use:"guard",body:[0,0],sh_n:[0,0]}]},
  }});
