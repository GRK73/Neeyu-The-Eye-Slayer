// 속눈썹 쌍단검. 가까운 손과 먼 손에 하나씩. weapon은 가까운 칼의 각도, weapon_f는 먼 칼이 아래팔에서 더 꺾인 각도다
(()=>{const K=carryKit([-112,-20],30,[-150,-120],-150,9),F=[-52,-6];
for(const p in K.poses)Object.assign(K.poses[p],{arm_f:p==="air"?[-10,30]:F,weapon_f:p==="air"?10:24});
const idle=K.carry.idle,run=K.carry.run; K.carry.idle=(q,p)=>{idle(q,p);const l=.5-.5*cyc(p,.2);q.arm_f=[F[0]+4*l,F[1]+7*l];}; K.carry.run=(q,p)=>{q.arm_n=[-176-8*cyc(p,.02),-160-10*cyc(p,.05)];q.weapon=-168-6*cyc(p,.1);q.arm_f=[-168+8*cyc(p,.5),-150+10*cyc(p,.55)];q.weapon_f=-10;};   // 두 칼을 뒤로 뻗고 낮게 달린다
Object.assign(K.keys.dash,{3:{arm_n:[-130,-60],weapon:-20,arm_f:[-120,-80],weapon_f:0},6:{arm_n:[-4,0],reach:1.2,weapon:-6,arm_f:[-170,-176],weapon_f:0},16:{arm_n:[-14,-10],reach:1.2,weapon:-16,arm_f:[-170,-176]},20:{arm_n:[-170,-150],reach:1,weapon:-150,arm_f:[-20,20]}}); K.keys.dash[30]={reach:1};
addWeapon("dagger",{name:"속눈썹 쌍단검",gear:["dagger","fist","fx_sword"],far:["daggerf","fistf"],blade:215,...K,
  combo:["attack1","attack2","attack3","attack4","attack5"],
  moves:{
attack1:{name:"단검 1 · 내려긋기",length:22,events:{hit_on:4,hit_off:7,cancel:9},fx:[{name:"trail",f:4,to:6,life:6}],keys:[
  {f:0},{f:2,ease:"in",hip:[-10,-40],lean:0,chest:-12,arm_n:[112,120],weapon:140,arm_f:[-80,-20],turn:1},
  {f:4,ease:"linear",hip:[44,-46],lean:18,chest:26,head:4,arm_n:[10,2],sh_n:[14,-22],reach:1.3,weapon:6,arm_f:[-150,-140],foot_f:[130,0,0],foot_n:[-108,4,-20],face:"shout"},
  {f:6,ease:"over",arm_n:[-32,-40],reach:1.2,weapon:-46,squash:[1.04,.97]},{f:10,ease:"inout",squash:[1,1],face:"normal"},{f:22,use:"guard",sh_n:[0,0],reach:1}]},
attack2:{name:"단검 2 · 먼 손 올려긋기",length:22,events:{hit_on:4,hit_off:7,cancel:9},fx:[{name:"trail",f:4,to:6,life:6,dir:1,hand:"f"}],keys:[
  {f:0,hip:[44,-46],lean:18,chest:26,head:4,arm_n:[-32,-40],sh_n:[14,-22],reach:1.2,weapon:-46,arm_f:[-150,-140],weapon_f:0,foot_f:[130,0,0],foot_n:[-108,4,-20],turn:1},
  {f:2,ease:"in",hip:[30,-56],lean:22,chest:30,arm_f:[-110,-100],arm_n:[-90,-90],weapon:-110,sh_n:[0,0],reach:1},
  {f:4,ease:"linear",hip:[56,-40],lean:14,chest:16,arm_f:[-14,-6],sh_f:[44,-4],reach_f:1.42,arm_n:[-140,-140],weapon:-150,face:"shout"},
  {f:6,ease:"over",hip:[52,-30],lean:4,chest:4,arm_f:[36,50],reach_f:1.3,squash:[.97,1.04]},{f:10,ease:"inout",squash:[1,1],face:"normal"},{f:22,use:"guard",sh_f:[0,0],reach_f:1}]},
attack3:{name:"단검 3 · 올려긋기",length:22,events:{hit_on:4,hit_off:7,cancel:9},fx:[{name:"trail",f:4,to:6,life:6,dir:1}],keys:[
  {f:0,hip:[52,-30],lean:4,chest:4,arm_f:[36,50],sh_f:[44,-4],reach_f:1.3,weapon_f:0,arm_n:[-140,-140],weapon:-150,foot_f:[130,0,0],foot_n:[-108,4,-20],turn:1},
  {f:2,ease:"in",hip:[36,-60],lean:22,chest:32,arm_n:[-104,-110],weapon:-120,arm_f:[60,80],sh_f:[0,0],reach_f:1},
  {f:4,ease:"linear",hip:[62,-44],lean:16,chest:22,arm_n:[-10,-10],sh_n:[14,-22],reach:1.32,weapon:-8,arm_f:[110,120],face:"shout"},
  {f:6,ease:"over",hip:[58,-26],lean:0,chest:-4,head:-6,arm_n:[30,40],reach:1.22,weapon:58,squash:[.97,1.04]},{f:10,ease:"inout",squash:[1,1],face:"normal"},{f:22,use:"guard",sh_n:[0,0],reach:1}]},
attack4:{name:"단검 4 · 두 번 찌르기",length:28,events:{hit_on:4,hit_off:12,rehit:9,thrust:4,thrust2:9,cancel:13},keys:[
  {f:0,hip:[58,-26],lean:0,chest:-4,arm_n:[30,40],sh_n:[14,-22],reach:1.22,weapon:58,arm_f:[110,120],weapon_f:0,foot_f:[130,0,0],foot_n:[-108,4,-20],turn:1},
  {f:2,ease:"in",hip:[36,-50],lean:12,chest:14,arm_f:[-130,-20],arm_n:[-60,10],weapon:20,sh_n:[0,0],reach:1},
  {f:4,ease:"linear",hip:[64,-48],lean:20,chest:28,arm_f:[0,4],sh_f:[46,-4],reach_f:1.44,arm_n:[-150,-20],weapon:0,face:"shout"},{f:7,ease:"in",hip:[56,-52],arm_f:[-90,0],sh_f:[0,0],reach_f:1},
  {f:9,ease:"linear",hip:[78,-58],lean:28,chest:38,head:8,arm_n:[-6,-2],sh_n:[30,-20],reach:1.46,weapon:-2,arm_f:[-150,-120],foot_f:[156,0,0],foot_n:[-124,10,-30]},
  {f:12,ease:"over",reach:1.36,squash:[1.05,.96]},{f:16,ease:"inout",squash:[1,1],face:"normal"},{f:28,use:"guard",sh_n:[0,0],reach:1}]},
attack5:{name:"단검 5 · 열십자 베기",length:44,events:{hit_on:9,hit_off:16,rehit:13,cancel:25},fx:[{name:"trail",f:8,to:11,life:5,hand:"f"},{name:"trail",f:13,to:16,life:8}],keys:[
  {f:0,hip:[78,-58],lean:28,chest:38,head:8,arm_n:[-6,-2],sh_n:[30,-20],reach:1.36,weapon:-2,arm_f:[-150,-120],weapon_f:0,foot_f:[156,0,0],foot_n:[-124,10,-30],turn:1},
  {f:6,ease:"in",body:[10,60],hip:[-10,-20],lean:-10,chest:-22,head:-8,arm_n:[126,140],sh_n:[0,2],reach:1,weapon:158,arm_f:[118,132],foot_f:[70,30,-10],foot_n:[-70,20,-50],stretch:[.95,1.07],face:"shout"},
  {f:9,ease:"linear",body:[24,70],lean:12,chest:18,arm_f:[8,2],sh_f:[46,-4],reach_f:1.44},{f:11,ease:"linear",arm_f:[-50,-60],reach_f:1.3,body:[34,50]},
  {f:13,ease:"linear",body:[44,20],hip:[40,-50],lean:24,chest:34,head:10,arm_n:[16,6],sh_n:[20,-22],reach:1.36,weapon:10,foot_f:[140,8,0],foot_n:[-118,10,-26],stretch:[1,1]},
  {f:16,ease:"over",body:[46,0],hip:[60,-78],lean:34,chest:48,head:16,arm_n:[-50,-62],reach:1.24,weapon:-70,arm_f:[-130,-140],sh_f:[0,0],reach_f:1,foot_f:[158,0,0],foot_n:[-130,6,-24],squash:[1.14,.87]},
  {f:26,ease:"inout",squash:[1,1],face:"normal"},{f:44,use:"guard",body:[0,0],sh_n:[0,0],reach:1}]},
air_attack:{name:"단검 공중 · 바람개비",length:30,base:"air",events:{hit_on:4,hit_off:15,rehit:9,cancel:17},fx:[{name:"trail",f:4,to:13,life:14}],keys:[
  {f:0},{f:3,ease:"linear",spin:-10,lean:6,chest:8,arm_n:[60,66],sh_n:[0,-4],reach:1.1,weapon:72,arm_f:[-120,-114],reach_f:1.1,weapon_f:0,foot_n:[-50,80,-50],foot_f:[40,94,-20],face:"shout"},
  {f:9,ease:"linear",spin:180,lean:10,chest:14,head:10},{f:14,ease:"over",spin:372},{f:18,ease:"inout",spin:360,face:"normal"},{f:30,use:"air",spin:360,sh_n:[0,0],reach:1,reach_f:1}]},
skill:{name:"단검 스킬 · 눈 깜짝할 새",length:70,events:{cast:9,cancel:54},fx:[{name:"trail",f:11,to:13,life:4},{name:"trail",f:16,to:18,life:4,dir:1,hand:"f"},{name:"trail",f:21,to:23,life:4},{name:"trail",f:26,to:28,life:4,dir:1,hand:"f"},{name:"trail",f:31,to:33,life:4}],keys:[
  {f:0},{f:8,ease:"linear",hip:[-10,-84],lean:30,chest:42,head:20,arm_n:[-170,-150],weapon:-160,arm_f:[-160,-150],weapon_f:0,foot_f:[120,0,0],foot_n:[-126,0,0],squash:[1.14,.87],turn:1},
  {f:11,ease:"linear",hip:[30,-46],lean:14,chest:20,head:6,arm_n:[40,40],sh_n:[14,-22],reach:1.26,weapon:46,arm_f:[-140,-140],squash:[1,1],face:"shout"},{f:13,ease:"inout",arm_n:[-40,-50],weapon:-56},
  {f:16,ease:"linear",arm_f:[-60,-60],sh_f:[44,-4],reach_f:1.36,arm_n:[-110,-110],weapon:-120,sh_n:[0,0],reach:1},{f:18,ease:"inout",arm_f:[36,50],arm_n:[60,80],weapon:90},
  {f:21,ease:"linear",arm_n:[40,40],sh_n:[14,-22],reach:1.26,weapon:46,arm_f:[-140,-140],sh_f:[0,0],reach_f:1},{f:23,ease:"inout",arm_n:[-40,-50],weapon:-56},
  {f:26,ease:"linear",arm_f:[-60,-60],sh_f:[44,-4],reach_f:1.36,arm_n:[-110,-110],weapon:-120,sh_n:[0,0],reach:1},{f:28,ease:"inout",arm_f:[36,50],arm_n:[60,80],weapon:90},
  {f:31,ease:"linear",arm_n:[40,40],sh_n:[14,-22],reach:1.26,weapon:46,arm_f:[-140,-140],sh_f:[0,0],reach_f:1},{f:33,ease:"over",hip:[50,-78],lean:30,chest:44,head:14,arm_n:[-46,-58],weapon:-66,foot_f:[146,0,0],foot_n:[-126,6,-22]},
  {f:44,ease:"in",squash:[1.06,.95]},{f:50,ease:"out",hip:[0,-30],lean:-2,chest:-6,head:0,arm_n:[-90,30],sh_n:[0,0],reach:1,weapon:60,arm_f:[-30,40],squash:[1,1],face:"shut"},{f:70,use:"guard",face:"normal"}]},
swap:{name:"단검 교체 · 돌아오는 칼날",length:44,events:{hit_on:9,hit_off:13,cast:9,cancel:20},keys:[
  {f:0},{f:6,ease:"in",hip:[-6,-80],lean:26,chest:36,head:16,arm_n:[-196,-240],weapon:-250,arm_f:[-20,40],weapon_f:20,foot_n:[-112,0,0],foot_f:[100,0,0],squash:[1.13,.88],turn:1},
  {f:9,ease:"linear",body:[0,40],hip:[0,6],lean:-8,chest:-12,head:-10,arm_n:[4,2],sh_n:[14,-14],reach:1.32,weapon:2,arm_f:[-176,-180],reach_f:1.3,foot_n:[-90,30,-50],foot_f:[90,34,10],squash:[1,1],stretch:[1.06,.97],face:"shout"},
  {f:13,ease:"over",body:[0,56],arm_n:[16,22],weapon:30},{f:20,ease:"in",body:[0,0],hip:[0,-50],lean:12,chest:16,head:4,arm_n:[-40,-20],reach:1,weapon:0,arm_f:[-120,-70],reach_f:1,foot_n:[-100,0,0],foot_f:[96,0,0],stretch:[1,1],squash:[1.08,.93],face:"normal"},{f:44,use:"guard",sh_n:[0,0],squash:[1,1]}]},
  }});})();
