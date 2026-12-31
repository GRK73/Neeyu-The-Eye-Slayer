// 니유의 뼈대와 동작. 뼈: [부모, x, y]. 동작은 sd-action-animation 스킬의 표기로 적고 _tools/moves.js가 뼈 회전으로 바꾼다.
const GROUND=986, chain=L=>L.filter(q=>q[1]>.001);
const along=(x,y,ax,ay,bx,by)=>((x-ax)*(bx-ax)+(y-ay)*(by-ay))/Math.hypot(bx-ax,by-ay);   // a에서 b 쪽으로 얼마나 갔는가(px)
const tipw=(p,b,ax,ay,bx,by,a,z)=>[[p],[bx,by],(x,y)=>{const k=sm(a,z,along(x,y,ax,ay,bx,by));return chain([[p,1-k],[b,k]]);}];
const legN=(x,y)=>{const k=sm(838,900,y+(653-x)*.35),f=sm(930,958,y);return chain([["t_n",1-k],["s_n",k*(1-f)],["f_n",k*f]]);};
// 뒷머리 갈래는 끝까지 뿌리와 같은 비율로 움직여야 얇아지지 않는다. 갈래마다 뿌리의 높이를 돌려준다
const lobe=(x,y)=>{const s=y>728?745:y>Math.min(635,575+(x-750)*1.3)?625:y>Math.min(512,447+(x-750)*1.15)?510:400,k=sm(725,775,x);return y+(s-y)*k;};
const RIG={
  ground:GROUND, view:[-460,-316,1860,1435], lift:{jump:[4,24,170],fall:170,air_attack:240}, stance:[0,0], speed:0,
  bones:{
    root:[null,560,GROUND], hip:["root",560,745], chest:["hip",535,690], head:["chest",548,490],
    hb1:["head",640,430], hb2:["hb1",672,560], hb3:["hb2",690,690], hl1:["head",450,490], hl2:["hl1",392,600], hl3:["hl2",372,700],
    hf1:["head",440,150], hf2:["hf1",340,220], hf3:["hf2",306,370], hn1:["head",620,130], hn2:["hn1",735,220], hn3:["hn2",818,340], lkn:["head",632,340], lkf:["head",368,360],
    ptf:["chest",452,552], ptb:["chest",548,550], ptn:["chest",600,548], ptg:["chest",510,552], pty:["chest",472,552], pouch:["hip",445,690],
    a1n:["chest",600,556], a2n:["a1n",632,622], hemn:["a2n",668,664], a1f:["chest",466,560], a2f:["a1f",428,626], hemf:["a2f",402,664],
    t_f:["hip",484,785], s_f:["t_f",470,866], f_f:["s_f",450,944], t_n:["hip",620,785], s_n:["t_n",646,868], f_n:["s_n",675,944],
    u_f:["hip",540,770], v_f:["u_f",540,858], w_f:["v_f",540,944], u_n:["hip",572,770], v_n:["u_n",572,858], w_n:["v_n",572,944], p_f:["hip",540,762], p_n:["hip",572,762],   // 옆모습 다리: 허벅지 · 정강이 · 발 · 반바지 자락
    wpn:["a2n",742,744], wpnf:["a2f",355,744], fxw:[null,560,560],   // 가까운 손에 쥔 무기
    fx:["root",560,560], fx2:["root",300,GROUND],
  },
  absolute:[], follow:[], ik:[], base:{},
  springs:[   // 몸보다 늦게 따라오는 것들
    {chain:["hb1","hb2","hb3"],tip:[705,800],k:210,d:15,max:20}, {chain:["hl1","hl2","hl3"],tip:[395,800],k:210,d:15,max:20},
    {chain:["hf1","hf2","hf3"],tip:[294,450],k:260,d:12,max:20}, {chain:["hn1","hn2","hn3"],tip:[858,398],k:260,d:12,max:20},
    {chain:["lkn"],tip:[622,462],k:320,d:15,max:16}, {chain:["lkf"],tip:[360,505],k:320,d:15,max:16},
    {chain:["ptf"],tip:[388,594],k:340,d:14,max:26}, {chain:["ptb"],tip:[602,623],k:340,d:14,max:22}, {chain:["ptn"],tip:[691,594],k:340,d:14,max:26}, {chain:["ptg"],tip:[539,625],k:340,d:14,max:22}, {chain:["pty"],tip:[440,630],k:340,d:14,max:22},
    {chain:["pouch"],tip:[424,765],k:300,d:13,max:24}, {chain:["hemn"],tip:[745,735],k:420,d:17,max:24}, {chain:["hemf"],tip:[360,730],k:420,d:17,max:24},
  ],
  alt:{thigh_f2_o:"thigh_f",thigh_f2:"thigh_f",boot_f2:"boot_f",warm_f2:"shin_f",bow_f2:"bow_f",thigh_n2_o:"thigh_n_o",shin_n2_o:"shin_n_o",boot_s_o:"boot_n_o",shin_n2:"shin_n",thigh_n2:"thigh_n",boot_s:"boot_n",shorts2:"shorts",short_f2:"shorts",short_n2:"shorts"}, over:["hand_n","sleeve_n","arm_n","cuff_n"],   // over: 때리는 순간 얼굴 앞으로 나오는 가까운 팔
  parts:{
    hairback:[["head"],[705,800],(x,y)=>{y=lobe(x,y);const a=sm(330,450,y),b=sm(440,580,y),c=sm(600,740,y);return chain([["head",1-a],["hb1",a*(1-b)],["hb2",a*b*(1-c)],["hb3",a*b*c]]);}],
    hair_l:[["head"],[395,800],(x,y)=>{const a=sm(480,540,y),b=sm(570,640,y),c=sm(680,740,y);return chain([["head",1-a],["hl1",a*(1-b)],["hl2",a*b*(1-c)],["hl3",a*b*c]]);}],
    horn_f:[["head"],[300,390],(x,y)=>{const d=along(x,y,500,140,330,240),a=sm(40,120,d),b=sm(200,260,y),c=sm(330,380,y);return chain([["head",1-a],["hf1",a*(1-b)],["hf2",a*b*(1-c)],["hf3",a*b*c]]);}], ball_f:"hf3",
    horn_n:[["head"],[825,345],(x,y)=>{const d=along(x,y,500,140,830,340),a=sm(70,170,d),b=sm(210,280,d),c=sm(315,360,d);return chain([["head",1-a],["hn1",a*(1-b)],["hn2",a*b*(1-c)],["hn3",a*b*c]]);}], ball_n:"hn3",
    hand_f:"a2f", sleeve_f:tipw("a2f","hemf",428,626,360,730,30,95), arm_f:[["a1f"],[428,640],(x,y)=>{const k=sm(604,634,y);return chain([["a1f",1-k],["a2f",k]]);}], cuff_f:"a2f",
    hand_n:"a2n", sleeve_n:tipw("a2n","hemn",632,622,745,735,40,120), arm_n:[["a1n"],[632,640],(x,y)=>{const k=sm(598,636,y);return chain([["a1n",1-k],["a2n",k]]);}], cuff_n:"a2n",
    thigh_f:"t_f", shin_f:[["s_f"],[450,960],(x,y)=>{const a=sm(822,872,y),f=.7*sm(925,965,y);return chain([["t_f",1-a],["s_f",a*(1-f)],["f_f",a*f]]);}], boot_f:"f_f", bow_f:"f_f",
    thigh_n:[["t_n"],[646,868],legN], thigh_n_o:[["t_n"],[646,868],legN], shin_n:[["s_n"],[675,944],legN], shin_n_o:[["s_n"],[675,944],legN], boot_n:[["f_n"],[675,980],legN], boot_n_o:[["f_n"],[675,980],legN], boot_s:"w_n", boot_s_o:"w_n", thigh_n2:"u_n", thigh_n2_o:"u_n", shin_n2:"v_n", shin_n2_o:"v_n", thigh_f2:"u_f", thigh_f2_o:"u_f", boot_f2:"w_f", bow_f2:"w_f",
    warm_f2:[["v_f"],[540,960],(x,y)=>{const f=.6*sm(918,956,y);return chain([["v_f",1-f],["w_f",f]]);}], shorts2:"hip", short_f2:"p_f", short_n2:"p_n",
    skin:[["chest"],[560,716],(x,y)=>{const h=.6*(1-sm(486,520,y)),k=sm(646,704,y);return chain([["head",h],["chest",(1-h)*(1-k)],["hip",(1-h)*k]]);}],
    corset:[["chest"],[535,690],(x,y)=>{const k=.4*sm(630,690,y);return chain([["chest",1-k],["hip",k]]);}],
    shorts:[["hip"],[560,800],(x,y)=>{const k=.5*sm(745,802,y),f=1-sm(505,590,x);return chain([["hip",1-k],["t_f",k*f],["t_n",k*(1-f)]]);}], belt:"hip", buckle:"hip", pouch:"pouch",
    petal_f:tipw("chest","ptf",452,552,388,594,0,34), petal_b:tipw("chest","ptb",548,550,602,623,0,34), petal_n:tipw("chest","ptn",600,548,691,594,0,40), petal_g:tipw("chest","ptg",510,552,539,625,0,34), petal_y:tipw("chest","pty",472,552,440,630,0,34), collar:"chest", bow:"chest",
    beads:[["chest"],[545,500],()=>[["head",.55],["chest",.45]]], ear:"head", face:"head", mouth:"head", mouth_open:"head", eyes_open:"head", eyes_closed:"head", eyes_hurt:"head", brows:"head", bangs:"head", band:"head", pin_f:"head", pin_n:"head",
    lock_n:[["head"],[622,462],(x,y)=>{const k=sm(320,440,y);return chain([["head",1-k],["lkn",k]]);}], star_n:"lkn", lock_f:[["head"],[360,505],(x,y)=>{const k=sm(385,480,y);return chain([["head",1-k],["lkf",k]]);}], star_f:"lkf",
    fx_slash:"fx", fx_slash2:"fx2",
  },
};
for(const n of RIG.over){RIG.parts[n+"x"]=RIG.parts[n];RIG.alt[n+"x"]=n;}
const SETUP={cx:560,ground:GROUND,center:[560,700],arm:{n:[-115.9,-134.2],f:[-60.1,-54.4]},turn:{n:-52,f:46},alt:Object.keys(RIG.alt).filter(n=>!n.endsWith("x")),over:RIG.over,
  sole:{f:[[-38,40],[-18,40],[26,34]],n:[[-42,40.5],[-20,40.5],[26,34]]},
  faces:{normal:["open","closed"],shout:["open","open"],pain:["hurt","open"],shut:["closed","closed"]}};
const POSES={
  // 서 있는 자세는 본보기 그림 그대로, 싸울 때는 몸을 낮추고 옆으로 선다
  stand:{hip:[0,-8],lean:0,chest:0,head:0,arm_n:[-116,-134],arm_f:[-60,-54],foot_n:[-115,0,0],foot_f:[112,0,0],turn:0},
  guard:{hip:[0,-26],lean:6,chest:9,head:2,arm_n:[-128,-88],arm_f:[-62,-18],foot_n:[-96,0,0],foot_f:[84,0,0],turn:.7},
  air:{hip:[0,0],lean:10,chest:12,head:2,arm_n:[-168,-195],arm_f:[-18,24],foot_n:[-66,38,-50],foot_f:[46,62,-14],turn:1},
};
// 달리기: 디딘 발은 일정한 속도로 뒤로 간다(미끄러지지 않는다). 한 바퀴에 두 번, 두 발이 다 뜨는 순간이 있어 보폭이 길어진다
const RT=28, RS=.30, RF=62, RB=-112; RIG.speed=(RF-RB)/(RS*RT/60);
const rfr=curve([[0,12],[.06,0],[.16,0],[.24,-18],[RS,-46],[.42,-80],[.57,-66],[.72,-34],[.86,2]]);
const roll=r=>{const p=r>0?[26,34]:[-42,40.5];return p[0]-rot(r,...p)[0];};   // 뒤꿈치나 앞코를 축으로 발이 구를 때 발목이 옮겨 가는 거리
const planted=p=>RF-(RF-RB)*p/RS-roll(rfr(p));
const rfx=curve([[0,planted(0)],[.08,planted(.08)],[.16,planted(.16)],[.24,planted(.24)],[RS,planted(RS)],[.41,-132],[.54,-88],[.67,0],[.79,58],[.91,76]]), rfh=curve([[0,0],[.1,0],[.2,0],[RS,0],[.41,38],[.54,70],[.67,72],[.79,54],[.91,20]]);
const runFoot=p=>{p-=Math.floor(p);return [p<RS?planted(p):rfx(p),p<RS?0:Math.max(0,rfh(p)),rfr(p)];};
const cyc=(p,at,n=1)=>Math.cos(2*Math.PI*n*(p-at));
const MOVES={
idle:{name:"대기",length:84,loop:true,base:"stand",smooth:true,front:true,blink:[52],keys:[{f:0},{f:42}],fn(q,p){const b=.5-.5*cyc(p,0),l=.5-.5*cyc(p,.12);q.hip=[1.5*b,-8-6*b];q.chest=2.4*b;q.head=-2.2*l;q.arm_n=[-116-4*l,-134-7*l];q.arm_f=[-60+4*l,-54+7*l];}},
run:{name:"달리기",length:RT,loop:true,smooth:true,keys:[{f:0,turn:1},{f:14}],fn(q,p){const up=cyc(p,.40,2),s=cyc(p,.02);   // up: 두 발이 뜬 순간 1, 무게를 받는 순간 -1
  q.foot_n=runFoot(p);q.foot_f=runFoot(p+.5);q.hip=[4+4*cyc(p,.3,2),-20+12*up];q.lean=17-2.5*cyc(p,.2,2);q.chest=23-4*cyc(p,.24,2);q.head=6-3.5*cyc(p,.3,2);q.squash=[1-.014*up,1+.016*up];
  q.sh_n=[-5*s,0];q.sh_f=[7*s,0];q.arm_n=[-112-56*s,-120-64*s];q.arm_f=[-96+64*s,-52+74*cyc(p,.06)];}},
dash:{name:"회피",length:30,events:{dash_start:3,dash_end:17,cancel:20},keys:[
  {f:0},{f:3,ease:"snap",hip:[-14,-50],lean:18,chest:24,head:8,arm_n:[-150,-120],arm_f:[-110,-70],foot_n:[-92,0,-22],foot_f:[74,0,0],squash:[1.08,.92]},
  {f:6,ease:"linear",hip:[26,-34],body:[0,6],lean:36,chest:45,head:20,arm_n:[-180,-192],arm_f:[-168,-182],foot_n:[-122,34,-70],foot_f:[72,22,4],squash:[1,1],stretch:[1.1,.94],turn:1},
  {f:16,ease:"inout",hip:[32,-38],lean:38,chest:48,head:22,foot_n:[-116,28,-68],foot_f:[78,14,6]},
  {f:20,ease:"over",body:[0,0],hip:[-20,-44],lean:-10,chest:-12,head:-6,arm_n:[-150,-110],arm_f:[-20,30],foot_n:[-88,0,0],foot_f:[88,0,10],stretch:[1,1],squash:[1.06,.94]},
  {f:30,use:"guard",squash:[1,1]}]},
jump:{name:"점프",length:24,events:{takeoff:4},keys:[
  {f:0},{f:4,ease:"snap",hip:[0,-62],lean:20,chest:26,head:10,arm_n:[-150,-165],arm_f:[-120,-80],foot_n:[-84,0,-8],foot_f:[70,0,0],squash:[1.12,.88]},
  {f:8,ease:"out",hip:[0,2],lean:0,chest:-5,head:-10,arm_n:[-158,-178],arm_f:[58,84],foot_n:[-40,30,-58],foot_f:[26,52,-40],squash:[1,1],stretch:[.92,1.12],turn:1},
  {f:24,use:"air",stretch:[1,1]}]},
fall:{name:"낙하",length:24,loop:true,smooth:true,base:"air",keys:[
  {f:0,lean:4,chest:0,head:8,arm_n:[-210,-228],arm_f:[44,72],foot_n:[-52,26,-40],foot_f:[46,48,-20]},{f:8,arm_n:[-218,-240],arm_f:[52,84],foot_n:[-56,31,-45],foot_f:[49,43,-15]},{f:16,arm_n:[-214,-236],arm_f:[48,80],foot_n:[-54,28,-43],foot_f:[48,46,-17]}]},
land:{name:"착지",length:20,events:{footstep:0,cancel:8},keys:[
  {f:0,ease:"snap",hip:[0,-36],lean:12,chest:16,head:6,arm_n:[-158,-140],arm_f:[-26,24],foot_n:[-80,0,-6],foot_f:[72,0,0],squash:[1.04,.96]},
  {f:3,ease:"soft",hip:[0,-66],lean:22,chest:29,head:16,arm_n:[-124,-96],arm_f:[-82,-50],foot_n:[-92,0,-10],foot_f:[80,0,0],squash:[1.16,.85]},
  {f:10,hip:[0,-20],lean:4,chest:5,head:0,squash:[.98,1.03],arm_n:[-128,-88],arm_f:[-62,-18],foot_n:[-94,0,0],foot_f:[82,0,0]},{f:20,use:"guard",squash:[1,1]}]},
// ── 연속 공격. 긴 소매를 채찍처럼 휘두른다. 앞 동작의 버티기 자세가 다음 동작의 첫 자세다
attack1:{name:"평타 1 · 내려치기",length:30,events:{hit_on:6,hit_off:10,cancel:14},fx:[{name:"slash",f:6,life:9,at:[176,-24],rot:-30,sweep:52,scale:[.96,.96]}],over:[5,15],keys:[
  {f:0},{f:3,ease:"out",hip:[-30,-38],lean:-10,chest:-18,head:-4,arm_n:[-246,-226],sh_n:[-4,12],arm_f:[-14,26],foot_f:[66,12,14]},
  {f:4,ease:"in",hip:[-34,-40],lean:-13,chest:-22,arm_n:[-240,-214]},
  {f:6,ease:"linear",hip:[34,-46],lean:18,chest:26,head:6,arm_n:[-346,-362],sh_n:[52,-4],reach:1.3,arm_f:[-128,-104],foot_f:[136,0,0],foot_n:[-118,4,-20],face:"shout",turn:1},
  {f:8,ease:"over",hip:[50,-58],lean:26,chest:37,head:10,arm_n:[-392,-406],sh_n:[46,-10],reach:1.14,arm_f:[-164,-190],squash:[1.06,.95]},
  {f:12,ease:"linear",arm_n:[-402,-420],reach:1,squash:[1,1]},{f:18,ease:"inout",face:"normal",hip:[45,-54],lean:23,chest:33},
  {f:30,use:"guard",sh_n:[0,0]}]},
attack2:{name:"평타 2 · 올려치기",length:30,events:{hit_on:6,hit_off:10,cancel:14},fx:[{name:"slash",f:6,life:9,at:[150,40],rot:24,sweep:-52,scale:[.96,-.96]}],keys:[
  {f:0,hip:[45,-54],lean:23,chest:33,head:10,arm_n:[-402,-420],sh_n:[46,-10],arm_f:[-164,-190],foot_f:[136,0,0],foot_n:[-118,4,-20],turn:1},
  {f:3,ease:"out",hip:[14,-70],lean:28,chest:42,head:14,arm_n:[-452,-470],sh_n:[0,0],arm_f:[-176,-214],sh_f:[-10,0],foot_n:[-104,0,0]},
  {f:4,ease:"in",hip:[10,-72],arm_f:[-180,-220]},
  {f:6,ease:"linear",hip:[42,-26],lean:6,chest:4,head:0,arm_f:[-30,-10],sh_f:[64,2],reach_f:1.36,arm_n:[-492,-520],face:"shout"},
  {f:8,ease:"over",body:[0,16],hip:[36,-4],lean:-10,chest:-18,head:-12,arm_f:[46,60],sh_f:[52,10],reach_f:1.16,arm_n:[-505,-535],foot_n:[-84,12,-46],foot_f:[108,0,0],squash:[.96,1.07]},
  {f:12,ease:"linear",arm_f:[54,72],reach_f:1},{f:14},{f:18,ease:"inout",face:"normal",body:[0,0],hip:[24,-20],lean:-7,chest:-12,squash:[1,1],foot_n:[-86,0,-18]},
  {f:30,use:"guard",sh_f:[0,0]}]},
attack3:{name:"평타 3 · 회전 내려찍기",length:56,events:{takeoff:5,hit_on:13,hit_off:24,slam:24,cancel:38},fx:[{name:"slash",f:13,life:8,at:[60,-140],rot:10,sweep:20,scale:[1.3,1.3]},{name:"slam",f:24,life:13,at:[170,0],scale:[1.3,1.3]}],over:[24,42],keys:[
  {f:0,body:[0,16],hip:[36,-4],lean:-10,chest:-18,head:-12,arm_f:[54,72],sh_f:[52,10],arm_n:[-505,-535],foot_n:[-84,12,-46],foot_f:[108,0,0],squash:[.96,1.07],turn:1},
  {f:5,ease:"snap",body:[0,0],hip:[-8,-70],lean:24,chest:34,head:14,arm_n:[-520,-545],arm_f:[-110,-66],sh_f:[0,0],foot_n:[-100,0,0],foot_f:[88,0,0],squash:[1.16,.84]},
  {f:10,ease:"in",body:[10,210],spin:-14,hip:[0,0],lean:-10,chest:-18,head:-10,arm_n:[-592,-575],sh_n:[0,12],arm_f:[60,94],foot_n:[-56,16,-56],foot_f:[40,70,-20],squash:[1,1],stretch:[.92,1.12],face:"shout"},
  {f:15,ease:"linear",body:[25,325],spin:170,lean:22,chest:32,head:20,arm_n:[-678,-690],reach:1.2,arm_f:[-60,10],foot_n:[-40,84,-40],foot_f:[48,96,-20],stretch:[1,1]},
  {f:20,ease:"in",body:[42,250],spin:340,lean:-6,chest:-14,head:-6,arm_n:[-606,-594],arm_f:[104,122],reach:1,foot_n:[-74,50,-50],foot_f:[70,66,0]},
  {f:24,ease:"over",body:[56,0],spin:360,hip:[28,-74],lean:33,chest:47,head:18,arm_n:[-756,-766],sh_n:[34,-8],arm_f:[-36,-42],sh_f:[24,-8],reach:1.18,reach_f:1.18,foot_n:[-124,0,-18],foot_f:[134,0,0],squash:[1.22,.78]},
  {f:30,ease:"linear",squash:[1,1],reach:1,reach_f:1,hip:[28,-68]},{f:40,ease:"inout",face:"normal",hip:[26,-64],lean:30,chest:43},
  {f:56,use:"guard",body:[0,0],sh_n:[0,0],sh_f:[0,0]}]},
air_attack:{name:"공중 공격",length:28,base:"air",events:{hit_on:6,hit_off:11,cancel:16},fx:[{name:"slash",f:6,life:9,at:[130,0],rot:-40,sweep:80,scale:[.96,.96]}],over:[6,18],keys:[
  {f:0},{f:4,ease:"in",spin:-16,lean:-12,chest:-22,head:-8,arm_n:[-238,-220],sh_n:[-4,12],arm_f:[20,60],foot_n:[-72,66,-64],foot_f:[66,84,10],face:"shout"},
  {f:6,ease:"linear",spin:10,lean:16,chest:24,head:8,arm_n:[-346,-360],sh_n:[50,0],reach:1.3,arm_f:[-130,-150]},
  {f:9,ease:"over",spin:30,lean:24,chest:38,head:12,arm_n:[-420,-438],reach:1.05,arm_f:[-174,-204],foot_n:[-84,42,-56],foot_f:[24,92,-28]},
  {f:16,ease:"inout",face:"normal",spin:28,reach:1},{f:28,use:"air",spin:0,sh_n:[0,0]}]},
hurt:{name:"피격",length:26,events:{cancel:16},keys:[
  {f:0,ease:"snap",hip:[-18,-24],lean:-14,chest:-20,head:12,arm_n:[-70,-34],arm_f:[-20,40],face:"pain",squash:[.94,1.05]},
  {f:3,ease:"out",hip:[-52,-32],lean:-24,chest:-36,head:-22,arm_n:[-40,-4],arm_f:[8,60],foot_n:[-128,0,0],foot_f:[62,20,26],squash:[1,1]},
  {f:12,ease:"inout",hip:[-42,-46],lean:4,chest:11,head:12,arm_n:[-104,-66],arm_f:[-56,-12],foot_f:[70,0,0]},{f:18,ease:"inout",hip:[-16,-32],lean:6,chest:9,head:4,arm_n:[-120,-80],face:"normal"},{f:26,use:"guard"}]},
down:{name:"쓰러짐",length:70,events:{floor:22},keys:[
  {f:0,ease:"out",hip:[-20,-20],lean:-14,chest:-22,head:12,arm_n:[-60,-20],arm_f:[0,50],face:"pain",squash:[.94,1.05]},
  {f:10,ease:"in",body:[-50,110],spin:-36,hip:[0,0],lean:-6,chest:-14,head:-16,arm_n:[-20,20],arm_f:[24,70],foot_n:[-40,20,-10],foot_f:[70,46,20],squash:[1,1],turn:1},
  {f:22,ease:"out",body:[-90,-112],spin:-82,lean:4,chest:6,head:8,arm_n:[20,60],arm_f:[40,86],foot_n:[-30,10,0],foot_f:[64,70,16],hair:[16,.55]},
  {f:30,ease:"in",body:[-112,-80],spin:-78,lean:8,chest:14,head:12,arm_n:[-10,30],arm_f:[14,50],foot_f:[60,40,10]},
  {f:38,ease:"out",body:[-125,-118],spin:-84,lean:-2,chest:-2,head:0,arm_n:[-40,-64],arm_f:[-30,10],foot_n:[-66,0,-6],foot_f:[44,20,0],hair:[20,.5]},{f:46,arm_n:[-48,-76],arm_f:[-40,-20],face:"shut"},{f:70}]},
};
let ANIMS={},COMBO=["attack1","attack2","attack3"]; for(const a in MOVES)ANIMS[a]=compileMove({...MOVES[a]},POSES,RIG.bones,SETUP);
// 무기를 든 가까운 팔은 언제나 얼굴 앞이고, 위팔은 언제나 어깨 망토 밑에서 나온다. 프레임마다 앞뒤가 바뀌지 않게 한 순서로 고정한다
for(const n of ["petal_b","petal_n"]){RIG.parts[n+"x"]=RIG.parts[n];RIG.alt[n+"x"]=n;} RIG.parts.arm_wx=RIG.parts.arm_n; RIG.alt.arm_wx="arm_n"; RIG.parts.collar_nx="chest"; RIG.alt.collar_nx="-";
// 무기마다 동작 묶음이 하나씩 있다. 동작 이름은 모두 같으므로 게임은 묶음만 바꿔 끼우면 된다
const SETS={none:{name:"맨손(임시)",anims:ANIMS,combo:COMBO}}, useWeapon=w=>{ANIMS=SETS[w].anims;COMBO=SETS[w].combo;};
Object.assign(RIG.parts,{sword:"wpn",fist:"wpn",swordx:"wpn",fistx:"wpn",fx_sword:"fxw"}); Object.assign(RIG.alt,{sword:"hand_n",fist:"hand_n",swordx:"sword",fistx:"fist",fx_sword:"fx_slash"});
for(const g of ["spear","hammer","staff","bow","gun","glove","dagger"]){RIG.parts[g]=RIG.parts[g+"x"]="wpn";RIG.alt[g]="hand_n";RIG.alt[g+"x"]=g;}
for(const g of ["daggerf","fistf","glovef"]){RIG.parts[g]="wpnf";RIG.alt[g]="hand_f";}   // 먼 손에 쥔 것
RIG.parts.bowdx="wpn";RIG.alt.bowdx="bowx";   // 시위를 당긴 활. 동작의 swap 구간에만 보인다
// 무기를 쥔 팔만 다른 이동 동작 한 벌. hold = [팔, 무기 각도], air = 공중에서. 달릴 때 sw만큼 흔들린다
function carryKit(hold,h,air,a,sw=8){const A=(d,e)=>[hold[0]+d,hold[1]+e],V=(d,e)=>[air[0]+d,air[1]+e],T=360*Math.round(h/360);
  return {poses:{stand:{arm_n:hold,weapon:h},guard:{arm_n:hold,weapon:h},air:{arm_n:air,weapon:a}},
  carry:{idle(q,p){const l=.5-.5*cyc(p,.12);q.arm_n=A(-2*l,-4*l);q.weapon=h-2*l;}, run(q,p){const s=cyc(p,.02),l=cyc(p,.09),b=cyc(p,.5,2);q.arm_n=A(-sw*2*s,-sw*1.7*l);q.weapon=h-sw*.7*cyc(p,.14)+3*b;}},
  keys:{dash:{3:{arm_n:A(-10,-20),weapon:h-8},6:{arm_n:A(4,2),weapon:h-10},16:{weapon:h-8},20:{arm_n:A(-6,-10),weapon:h-2}},
    jump:{4:{arm_n:A(-6,-14),weapon:h-8},8:{arm_n:V(0,0),weapon:a}}, fall:{0:{arm_n:V(10,10),weapon:a+5},8:{arm_n:V(15,16),weapon:a+10},16:{arm_n:V(12,12),weapon:a+7}},
    land:{0:{arm_n:A(4,-4),weapon:h+4},3:{arm_n:A(-10,-24),weapon:h-10},10:{arm_n:hold,weapon:h}}, hurt:{0:{arm_n:A(18,22),weapon:h+14},3:{arm_n:A(34,36),weapon:h+24},12:{arm_n:A(-2,-10),weapon:h-10},18:{arm_n:hold,weapon:h}},
    down:{0:{arm_n:A(16,18),weapon:h+12},10:{arm_n:[-80,-10],weapon:18+T},22:{arm_n:[-112,-98],weapon:-82+T},30:{arm_n:[-108,-92],weapon:-76+T},38:{arm_n:[-114,-99],weapon:-84+T},46:{arm_n:[-114,-99],weapon:-84+T}}}};}
const GEAR_SIZE={sword:1.35,spear:1.35,hammer:1.35,staff:1.15,bow:1.15,gun:1.15,glove:1.25,dagger:1.3};   // 무기 크기. 근접 무기는 닿는 거리에 맞춰 더 크다. draw_parts.py의 GROW와 같게 둔다. blade는 키우기 전 길이로 적는다
function addWeapon(id,w){
  const poses={},S={...SETUP,gear:w.gear,far:w.far,follow:w.follow,blade:w.blade*GEAR_SIZE[id],always:true,over:[...w.gear.filter(g=>!g.startsWith("fx_")),"sleeve_n","arm_w","petal_b","petal_n","collar_n","cuff_n"]}, anims={};
  for(const p in POSES)poses[p]={...POSES[p],...w.poses[p]};
  for(const a in MOVES){let m=w.moves[a]; if(!m){const K=(w.keys||{})[a]||{},fs=MOVES[a].keys.map(k=>k.f); for(const f in K)if(!fs.includes(+f))throw Error(`${id}.${a}: ${f}프레임 키가 원래 동작에 없다`); m={...MOVES[a],carry:(w.carry||{})[a],keys:MOVES[a].keys.map(k=>({...k,...K[k.f]}))};}
    anims[a]=compileMove({...m},poses,RIG.bones,S);}
  for(const a in w.moves)if(!anims[a])anims[a]=compileMove({...w.moves[a]},poses,RIG.bones,S);   // 스킬처럼 이 무기에만 있는 동작
  SETS[id]={name:w.name,anims,combo:w.combo}; useWeapon(id);
}
