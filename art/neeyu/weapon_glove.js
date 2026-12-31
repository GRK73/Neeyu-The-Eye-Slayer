// 눈탱이 권갑. 두 주먹을 앞에 든 권투 자세. 주먹은 아래팔이 향하는 쪽을 따라가므로 weapon은 거기서 더 꺾는 각도다
(()=>{const K=carryKit([-64,6],0,[-70,10],0,6),F=[-34,12];
for(const p in K.poses)K.poses[p].arm_f=p==="air"?[-10,30]:F;
const idle=K.carry.idle,run=K.carry.run; K.carry.idle=(q,p)=>{idle(q,p);q.weapon=0;const l=.5-.5*cyc(p,.2);q.arm_f=[F[0]+4*l,F[1]+7*l];}; K.carry.run=(q,p)=>{run(q,p);q.weapon=0;const s=cyc(p,.02);q.arm_f=[F[0]+18*s,F[1]+14*s];};
for(const a in K.keys)for(const f in K.keys[a])K.keys[a][f].weapon=0;
addWeapon("glove",{name:"눈탱이 권갑",gear:["glove","fx_sword"],far:["glovef"],follow:true,blade:80,...K,
  combo:["attack1","attack2","attack3","attack4"],
  moves:{
attack1:{name:"권갑 1 · 잽",length:22,events:{hit_on:4,hit_off:7,thrust:4,cancel:9},keys:[
  {f:0},{f:2,ease:"in",hip:[-10,-36],lean:2,chest:-6,arm_f:[-120,-10],arm_n:[-70,10],turn:1},
  {f:4,ease:"linear",hip:[42,-40],lean:14,chest:20,head:4,arm_f:[0,3],sh_f:[44,-4],reach_f:1.42,arm_n:[-96,8],foot_f:[126,0,0],foot_n:[-104,2,-14],face:"shout"},
  {f:6,ease:"over",reach_f:1.34,squash:[1.04,.97]},{f:11,ease:"inout",reach_f:1.1,arm_f:[-14,6],squash:[1,1],face:"normal"},{f:22,use:"guard",sh_f:[0,0],reach_f:1}]},
attack2:{name:"권갑 2 · 스트레이트",length:26,events:{hit_on:5,hit_off:8,thrust:5,cancel:11},keys:[
  {f:0,hip:[42,-40],lean:14,chest:20,head:4,arm_f:[-14,6],sh_f:[44,-4],reach_f:1.1,arm_n:[-96,8],foot_f:[126,0,0],foot_n:[-104,2,-14],turn:1},
  {f:3,ease:"in",hip:[10,-46],lean:6,chest:-4,arm_n:[-150,-10],sh_n:[-10,0],arm_f:[-40,20],sh_f:[0,0],reach_f:1},
  {f:5,ease:"linear",hip:[66,-50],lean:22,chest:32,head:6,arm_n:[-2,1],sh_n:[34,-20],reach:1.5,arm_f:[-110,30],foot_f:[146,0,0],foot_n:[-120,8,-28],face:"shout"},
  {f:8,ease:"over",reach:1.4,squash:[1.05,.96]},{f:13,ease:"inout",reach:1.14,arm_n:[-16,4],squash:[1,1],face:"normal"},{f:26,use:"guard",sh_n:[0,0],reach:1}]},
attack3:{name:"권갑 3 · 연타",length:32,events:{hit_on:4,hit_off:15,rehit:8,rehit2:12,thrust:4,thrust2:8,thrust3:12,cancel:17},keys:[
  {f:0,hip:[66,-50],lean:22,chest:30,head:6,arm_n:[-16,4],sh_n:[34,-20],reach:1.14,arm_f:[-110,30],foot_f:[146,0,0],foot_n:[-120,8,-28],turn:1},
  {f:2,ease:"in",hip:[44,-44],chest:16,arm_f:[-130,-6],arm_n:[-90,10],sh_n:[0,0],reach:1},
  {f:4,ease:"linear",hip:[60,-46],chest:30,arm_f:[4,8],sh_f:[46,-4],reach_f:1.44,arm_n:[-140,-6],face:"shout"},{f:6,ease:"in",arm_f:[-90,10],sh_f:[0,0],reach_f:1,arm_n:[-120,0],chest:12},
  {f:8,ease:"linear",hip:[70,-50],chest:36,arm_n:[2,4],sh_n:[34,-20],reach:1.48,arm_f:[-140,-6]},{f:10,ease:"in",arm_n:[-90,10],sh_n:[0,0],reach:1,arm_f:[-120,0],chest:14},
  {f:12,ease:"linear",hip:[76,-54],lean:26,chest:38,arm_f:[-4,-2],sh_f:[50,-6],reach_f:1.5,arm_n:[-140,-10]},{f:15,ease:"over",reach_f:1.38,squash:[1.05,.96]},
  {f:20,ease:"inout",squash:[1,1],reach_f:1.1,arm_f:[-30,8],face:"normal"},{f:32,use:"guard",sh_f:[0,0],reach_f:1}]},
attack4:{name:"권갑 4 · 어퍼컷",length:46,events:{hit_on:9,hit_off:14,launch:9,cancel:19},fx:[{name:"trail",f:8,to:11,life:9,dir:1}],keys:[
  {f:0,hip:[76,-54],lean:26,chest:36,head:6,arm_f:[-30,8],sh_f:[50,-6],reach_f:1.1,arm_n:[-140,-10],foot_f:[146,0,0],foot_n:[-120,8,-28],turn:1},
  {f:6,ease:"in",hip:[20,-92],lean:36,chest:52,head:22,arm_n:[-170,-160],arm_f:[-60,20],sh_f:[0,0],reach_f:1,foot_f:[128,0,0],foot_n:[-116,0,0],squash:[1.14,.86]},
  {f:9,ease:"linear",body:[26,40],hip:[40,0],lean:-2,chest:-8,head:-10,arm_n:[-6,30],sh_n:[26,-6],reach:1.36,arm_f:[-130,-60],foot_f:[84,20,-20],foot_n:[-70,22,-56],face:"shout",squash:[1,1],stretch:[.92,1.12]},
  {f:13,ease:"over",body:[34,96],hip:[34,8],lean:-14,chest:-26,head:-20,arm_n:[70,86],sh_n:[14,10],reach:1.4,arm_f:[-150,-100],foot_f:[70,40,-30],foot_n:[-56,34,-60]},
  {f:19,ease:"in",body:[34,86],arm_n:[78,96],reach:1.2,stretch:[1,1]},{f:27,ease:"out",body:[20,0],hip:[6,-60],lean:14,chest:18,head:6,arm_n:[-20,30],sh_n:[0,0],reach:1,arm_f:[-40,6],foot_f:[90,0,0],foot_n:[-98,0,0],squash:[1.1,.92],face:"normal"},{f:46,use:"guard",body:[0,0],squash:[1,1]}]},
air_attack:{name:"권갑 공중 · 두 주먹",length:26,base:"air",events:{hit_on:4,hit_off:12,rehit:9,thrust:4,thrust2:9,cancel:13},keys:[
  {f:0},{f:2,ease:"in",lean:4,chest:0,arm_f:[-130,-20],arm_n:[-70,20]},
  {f:4,ease:"linear",spin:6,lean:16,chest:26,head:6,arm_f:[10,16],sh_f:[46,0],reach_f:1.42,arm_n:[-150,-10],foot_n:[-80,44,-60],foot_f:[40,80,-20],face:"shout"},{f:7,ease:"in",arm_f:[-80,10],sh_f:[0,0],reach_f:1,chest:8},
  {f:9,ease:"linear",spin:12,lean:20,chest:36,arm_n:[-14,-8],sh_n:[34,-20],reach:1.48,arm_f:[-140,-10]},{f:12,ease:"over",reach:1.36},{f:16,ease:"inout",face:"normal",reach:1.1},{f:26,use:"air",spin:0,sh_n:[0,0],reach:1}]},
skill:{name:"권갑 스킬 · 밤탱이 만들기",length:76,events:{flurry_on:9,flurry_off:38,finish:49,cancel:60},keys:[
  {f:0},{f:7,ease:"in",hip:[-20,-60],lean:8,chest:-6,head:4,arm_f:[-140,-10],arm_n:[-140,-10],foot_f:[112,0,0],foot_n:[-116,0,0],squash:[1.08,.93],turn:1,face:"shout"},
  ...[...Array(10).keys()].flatMap(i=>{const n=i%2,u=[8,-6,14,0,-10,10,-2,16,-8,4][i];return [{f:9+i*3,ease:"out",hip:[56+4*n,-48-4*n],lean:20,chest:n?36:24,head:4,squash:[1,1],[n?"arm_n":"arm_f"]:[u,u+2],[n?"sh_n":"sh_f"]:n?[34,-20]:[46,-4],[n?"reach":"reach_f"]:n?1.5:1.44,[n?"arm_f":"arm_n"]:[-126,4],[n?"sh_f":"sh_n"]:[0,0],[n?"reach_f":"reach"]:1}];}),
  {f:39,ease:"out",arm_f:[-60,10],sh_f:[0,0],reach_f:1,arm_n:[-120,0],sh_n:[0,0],reach:1},
  {f:46,ease:"linear",hip:[-40,-80],lean:-4,chest:-20,head:-2,arm_n:[-168,-56],sh_n:[-14,4],arm_f:[-10,24],foot_f:[90,14,14],foot_n:[-130,0,0],squash:[1.12,.9]},
  {f:49,ease:"linear",hip:[84,-62],lean:32,chest:46,head:12,arm_n:[-4,0],sh_n:[40,-22],reach:1.62,arm_f:[-160,-120],foot_f:[166,0,0],foot_n:[-136,14,-40],squash:[1,1],stretch:[1.08,.95]},
  {f:53,ease:"over",reach:1.5,stretch:[1,1],squash:[1.08,.93]},{f:62,ease:"inout",squash:[1,1],face:"normal",reach:1.2},{f:76,use:"guard",sh_n:[0,0],reach:1}]},
swap:{name:"권갑 교체 · 땅 울리기",length:50,events:{hit_on:19,hit_off:22,slam:21,cancel:31},fx:[{name:"slam",f:21,life:15,at:[120,0],scale:[1.9,1.5]}],keys:[
  {f:0},{f:5,ease:"snap",hip:[0,-92],lean:30,chest:42,head:16,arm_n:[-120,-90],arm_f:[-110,-80],foot_n:[-104,0,0],foot_f:[100,0,0],squash:[1.2,.82],turn:1},
  {f:13,ease:"out",body:[10,250],hip:[0,6],lean:-14,chest:-26,head:-16,arm_n:[96,124],sh_n:[4,6],reach:1.2,arm_f:[92,120],sh_f:[10,4],reach_f:1.2,foot_n:[-44,70,-60],foot_f:[40,96,-20],squash:[1,1],stretch:[.9,1.14],face:"shout"},
  {f:17,ease:"in",body:[14,268],spin:-10,stretch:[1,1]},
  {f:21,ease:"over",body:[20,0],spin:0,hip:[30,-112],lean:44,chest:62,head:26,arm_n:[-30,-14],sh_n:[16,-14],reach:1.24,arm_f:[-26,-10],sh_f:[30,-14],reach_f:1.24,foot_n:[-126,0,-14],foot_f:[136,0,0],squash:[1.34,.7]},
  {f:28,ease:"linear",squash:[1,1]},{f:34,ease:"inout",face:"normal"},{f:50,use:"guard",body:[0,0],sh_n:[0,0],sh_f:[0,0],reach:1,reach_f:1}]},
  }});})();
