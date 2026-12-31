# 처음 켰을 때 나오는 두루마리: 종이와 먹그림. 사용(프로젝트 맨 위 폴더에서): python art/story/scroll.py game → game/story/art/*.png
# 장면은 아래 SCENES에 벡터로 그리고(니유·몹·소품은 게임 그림 그대로), ink()가 종이에 먹과 옅은 물감으로 그린 것처럼 바꾼다
import sys,os,io,base64
import numpy as np,cv2
from PIL import Image
from playwright.sync_api import sync_playwright
here=os.path.dirname(os.path.abspath(__file__)); out=os.path.join(sys.argv[1],"story","art"); os.makedirs(out,exist_ok=True); W,H=1500,640
read=lambda f:open(os.path.join(here,"..",f),encoding="utf-8").read()
props=read("world/props.py"); JS=read("mobs/mobs.js")+"\n"+read("mobs/captains.js")+"\n"+read("mobs/bosses.js")+"\n"+props[props.index("r'''")+4:props.rindex("'''")]
JS+=r'''
const mob=(id,x,y,s,t=0,p=-1,k=1,d=1)=>g(`translate(${x} ${y}) scale(${s*d} ${s})`,[...MOBS,...BOSSES,...CAPTAINS].find(m=>m.id===id).draw(t,p,k));
const art=(n,x,y,s=1,d=1)=>g(`translate(${x} ${y}) scale(${s*d} ${s}) translate(${-ART[n][0]/2} ${-ART[n][1]})`,ART[n][2]());
const wash=(x,y,a,b,c,o=.5)=>`<ellipse cx="${x}" cy="${y}" rx="${a}" ry="${b}" fill="${c}" opacity="${o}" filter="url(#soft)"/>`;
const land=(d,f,w=6)=>pa(d,f,OL,w);
// 지붕이 휘고 굴뚝이 있는 작은 집. broke면 무너진 집
const house=(x,y,s,roof="#b0623e",o={})=>g(`translate(${x} ${y}) scale(${s}) rotate(${o.r||0})`,(o.broke?
  pa("M-70 0V-62L-52 -84L-34 -60L-14 -96L6 -58L30 -70L70 -30V0Z","#8a7466",OL,6)+pa("M-92 -58L-40 -118L-26 -102L-60 -52Z",roof,OL,6)+pa("M34 -66L84 -22M10 -56L60 -96M-20 -92L4 -132","none",OL,9)+pa("M-22 0V-36H8V0","#2a1a20",OL,5)+pa("M28 -40l22 6l-6 22l-20 -6Z","#2a1a20",OL,5):
  pa("M34 -136V-168H56V-116Z","#9a8478",OL,6)+pa("M-66 0V-78H66V0Z","#ead9bc",OL,6)+pa("M-92 -70Q-52 -92 -34 -148H34Q52 -92 92 -70Q0 -84 -92 -70Z",roof,OL,6)+pa("M-60 -92Q0 -104 60 -92M-44 -116Q0 -124 44 -116","none",OL,3)+pa("M-20 0V-40Q-4 -56 12 -40V0Z","#7a4c38",OL,5)+pa("M28 -52H52V-28H28ZM40 -52V-28M28 -40H52",o.dark?"#4a3c44":"#ffd668",OL,4)+pa("M-52 -52H-32V-30H-52Z",o.dark?"#4a3c44":"#ffd668",OL,4)));
const smoke=(x,y,s=1,c="#b8a898")=>g(`translate(${x} ${y}) scale(${s})`,pa("M0 0Q-16 -20 2 -38Q20 -56 4 -80Q-10 -98 12 -122","none",c,9)+pa("M12 -122Q26 -138 40 -124Q48 -106 30 -104","none",c,7));
// 마을의 눈까리들: 모자를 쓰고 망토를 둘렀다. hat 0 두건 1 밀짚모자 2 털모자, w 달아난다, up 두 손을 든다, joy 반갑다, shut 눈을 감았다, sad 운다, sleep 존다, tool 손에 든 것
const folk=(x,y,s,c="#7a8a5a",o={})=>g(`translate(${x} ${y}) scale(${s*(o.d||1)} ${s}) rotate(${o.r||0})`,(o.w?leg(12,-26,26,-4,6,-12)+leg(-12,-26,-24,0,-4,14):leg(12,-26,14,0,2,14)+leg(-12,-26,-14,0,-2,14))
  +pa("M-34 -72Q-54 -22 -40 -14Q0 -4 40 -14Q54 -22 34 -72Z",c,OL,6)+(o.up?arm(-34,-70,-54,-108,8,7)+arm(34,-70,54,-110,-8,7):arm(34,-50,50,-32,-6,7))
  +eye({y:-68,r:40,col:o.eye||"blue",form:[1.05,.97],seed:o.seed||x*.013,lw:6,ir:.62,look:o.joy?[-.2,.02]:o.up?[-.1,-.12]:o.sleep?[-.14,.2]:[-.2,.03],ps:o.joy?1.25:o.up?.55:o.sad?.8:1.15,lid:o.shut?1:o.sleep?.46:o.sad&&!o.up?.16:0,low:o.sleep||o.shut?0:o.joy?.24:o.sad||o.up?0:.13,la:o.sad&&!o.up?12:0,skin:"#f7e9ec"})+(o.shut?pa("M-34 -62Q-8 -46 20 -60M-24 -55l-5 9M-8 -52v10M8 -54l5 9","none",OL,6):"")+(o.up?"":arm(-30,-48,-46,-34,8,7))
  +(o.sad?drop(-34,-44,.62)+drop(26,-40,.5):"")
  +g("translate(0 -13)",o.hat===1?pa("M-62 -88Q0 -112 62 -88Q34 -78 0 -78Q-34 -78 -62 -88Z","#e2bd6a",OL,5)+pa("M-30 -92Q-26 -128 0 -130Q26 -128 30 -92Q0 -100 -30 -92Z","#efd08a",OL,5)+pa("M-30 -97Q0 -106 30 -97","none",c,6)
   :o.hat===2?pa("M-37 -86Q-34 -126 0 -128Q34 -126 37 -86Q0 -100 -37 -86Z",o.hair||c,OL,5)+pa("M-40 -84Q0 -100 40 -84","none",OL,15)+pa("M-40 -84Q0 -100 40 -84","none","#ead9bc",7)+ci(0,-134,10,"#ead9bc",OL,5)
   :pa("M-44 -64Q-46 -118 0 -120Q46 -118 44 -64Q36 -98 0 -98Q-36 -98 -44 -64Z",o.hair||c,OL,5)+pa("M40 -74q18 2 20 18q-14 2 -22 -8Z",o.hair||c,OL,4))+(o.tool||""));
const lamp=(x,y)=>wash(x,y,70,70,"#ffc23a",.75)+pa(`M${x-10} ${y-14}H${x+10}L${x+13} ${y+14}H${x-13}ZM${x} ${y-14}V${y-26}`,"#ffdf7a",OL,4);
const gear=(x,y,r,n=9,c="#b08a5a")=>pa(star(x,y,n*2,r*1.18,r*.96,0),c,OL,5)+ci(x,y,r*.46,"#e9d6b0",OL,5)+ci(x,y,r*.13,OL);
const pine=(x,y,s,c="#5f7a58")=>g(`translate(${x} ${y}) scale(${s})`,pa("M-6 0V-30H6V0Z","#7a5a48",OL,5)+pa("M-44 -24L-16 -66H-32L-8 -106H-20L0 -146L20 -106H8L32 -66H16L44 -24Q0 -12 -44 -24Z",c,OL,6));
const fire=(x,y,s,k=0)=>wash(x,y-30*s,60*s,60*s,"#ff8a2a",.5)+g(`translate(${x} ${y}) scale(${s})`,pa(`M-26 0C-46 -28 -20 -44 -24 -72C-8 -60 -10 -44 -4 -40C-6 -70 ${6+k} -84 ${8+k} -110C28 -82 20 -60 24 -48C30 -54 30 -62 28 -70C48 -44 44 -12 26 0Z`,"#e8502a",OL,5)+pa("M-10 0C-22 -20 -4 -28 -2 -46C10 -34 20 -18 10 0Z","#ffc84a"));
const nee=(n,x,y,h,o="")=>{const q=NEE[n],k=h/q.tall;return `<image href="${q.src}" x="${x-q.cx*k}" y="${y-q.foot*k}" width="${q.w*k}" height="${q.h*k}" ${o}/>`;};
const flip=(x,s)=>`<g transform="translate(${2*x} 0) scale(-1 1)">${s}</g>`;
const cloudy=(x,y,s,c="#efe6d6")=>g(`translate(${x} ${y}) scale(${s})`,pa("M-90 20Q-112 -6 -78 -14Q-74 -46 -38 -36Q-14 -68 20 -40Q60 -52 62 -18Q100 -16 88 20Z",c,OL,4)+pa("M-60 6Q-50 -10 -34 0M6 -8Q22 -22 36 -6","none",OL,3));
const caps=(x,y,s,inside,o=1)=>g(`translate(${x} ${y}) scale(${s})`,`<g opacity="${o}">`+pa("M-150 0L-132 -46H132L150 0Z","#8d7a68",OL,8)+pa("M-122 -44V-290Q-120 -384 0 -384Q120 -384 122 -290V-44Z","#cfe6de",OL,8)+inside+pa("M-106 -150V-270Q-104 -316 -74 -340","none","#fff",6,'opacity=".8"')+pa("M-138 -310Q-126 -406 0 -406Q126 -406 138 -310L122 -306Q112 -384 0 -384Q-112 -384 -122 -306Z","#b08a5a",OL,7)+ci(0,-412,13,"#d03a3a",OL,6)+[-70,0,70].map(q=>ci(q,-22,9,"#e9c65a",OL,5)).join("")+`</g>`);
const SCENES=[
// 1. 눈 감은 달 아래 잠드는 마을
()=>wash(1080,170,330,220,"#f0d9a0",.8)+ci(1080,170,112,"#ffe9a8",OL,6)+pa("M1016 176Q1080 226 1144 176","none",OL,7)+[0,1,2,3,4].map(i=>{const u=i/2-1;return pa(`M${1080+u*58} ${200-u*u*18}l${u*14} 20`,"none",OL,6);}).join("")+cloudy(860,130,1.1)+cloudy(1290,236,.9)+[[300,70],[420,150],[620,60],[200,170],[720,190],[1380,80]].map(([x,y])=>spark(x,y,15,"#ffe79a",3)).join("")
 +wash(300,420,380,140,"#8fa06a",.55)+land("M-90 470Q180 300 420 410Q600 300 830 420Q1080 320 1290 420Q1420 380 1600 430V740H-90Z","#b9c08a",5)+pine(120,410,.8)+pine(200,392,1)+pine(1330,412,.9)+pine(1410,408,1.1)+pine(610,372,.7)
 +wash(760,560,700,70,"#d9b878",.6)+land("M-90 520Q340 460 760 506Q1140 548 1600 490V740H-90Z","#dcc894",6)+smoke(376,322,.9)+smoke(1020,322,.5)+house(330,500,1.15,"#b0623e")+house(580,488,.86,"#8a6a4a")+house(975,506,1.2,"#a8503a")+house(1210,508,.95,"#7a7a58")
 +pa("M720 560Q760 548 800 560V600Q760 612 720 600Z","#a89a8a",OL,6)+pa("M726 560V508M794 560V508M714 512L760 484L806 512Z","#8a5a44",OL,6)+art("bush",470,540,.5)+art("bush",1110,560,.55)
 +folk(640,606,1.2,"#8a9a5a",{d:-1,hat:1,eye:"green"})+folk(872,608,1.22,"#b0705a",{hair:"#6a4a3a",eye:"amber"})+folk(946,608,.84,"#6a8a9a",{hat:2})+folk(408,590,1.02,"#a8885a",{sleep:1,hat:1})+art("fence",180,574,.8)+art("fence",1340,580,.8),
// 2. 하늘이 눈을 뜨고 마왕이 내려온다
()=>wash(620,190,640,260,"#b84a3a",.5)+wash(620,190,340,200,"#e8a05a",.6)+`<g transform="translate(110 -4) scale(.92)">`+[...Array(26)].map((_,i)=>{const a=i*2*PI/26,r=i%2?250:300;return pa(`M${560+cos(a)*200} ${200+sin(a)*150}L${560+cos(a)*r*1.35} ${200+sin(a)*r*.95}`,"none","#8a3a34",i%2?4:7);}).join("")
 +pa("M340 200Q450 60 560 58Q670 60 780 200Q670 330 560 332Q450 330 340 200Z","#fff4dc",OL,9)+pa("M352 190Q420 176 440 150M768 190Q700 176 684 140M380 240Q430 230 450 250M740 250Q700 240 676 262","none","#c8403a",5)+ci(560,196,92,"#d84a34",OL,7)+ci(560,196,64,"#f0903a")+el(560,196,20,60,OL)+ci(530,160,17,"#fff")+pa("M330 190Q440 34 560 34Q680 34 790 190","none",OL,13)+"</g>"
 +wash(200,470,500,120,"#6a4a58",.55)+land("M-90 430Q200 380 420 440Q640 400 800 470Q1000 440 1180 486Q1360 460 1600 490V740H-90Z","#a88a78",6)
 +mob("bat",190,330,.8,.3)+mob("bat",1010,330,.72,.9)+mob("bat",330,200,.52,1.3)+mob("bat",1210,360,.6,.1)+mob("bat",960,180,.44,.6)+mob("bat",1330,240,.42,1.2)+mob("bat",110,190,.42,.7)
 +mob("guard",150,606,1,.2,-1,1,-1)+mob("horn",330,622,.92,.5,-1,1,-1)+mob("wizard",850,606,.95,.4,-1,1,-1)+mob("cry",980,626,.8,.6,-1,1,-1)+mob("worm",470,634,.6,.2,-1,1,-1)+mob("boss3",620,612,.76,.4,-1,1,-1)
 +house(1200,530,.85,"#a8503a",{dark:1})+house(1390,530,1,"#8a6a4a",{dark:1})+folk(1130,622,1,"#8a9a5a",{up:1,w:1,d:-1,sad:1,hat:1,eye:"green"})+folk(1222,624,.72,"#6a8a9a",{up:1,w:1,d:-1,sad:1,hat:2})+folk(1330,622,1.02,"#b0705a",{up:1,w:1,d:-1,sad:1,eye:"amber"}),
// 3. 무너진 마을, 살아남은 몇 사람
()=>wash(780,250,640,220,"#c8602a",.55)+wash(420,130,460,130,"#5a4a50",.6)+wash(1120,120,460,130,"#5a4a50",.6)+[[260,70,1.8],[560,96,1.5],[930,60,2],[1260,100,1.6]].map(([x,y,s])=>cloudy(x,y,s,"#8a7a78")).join("")
 +[[230,130],[640,170],[1010,120],[1320,170]].map(([x,y])=>g(`translate(${x} ${y})`,pa("M-26 0Q0 -22 26 0Q0 18 -26 0Z","#ffd48a",OL,5)+el(0,-1,4,10,OL))).join("")
 +land("M-90 440Q260 390 520 430Q800 390 1060 436Q1300 400 1600 440V740H-90Z","#9a7a68",6)+house(210,470,1.2,"#8a4a3a",{broke:1})+house(520,456,1,"#6a5648",{broke:1,r:-4})+house(1000,462,1.1,"#8a4a3a",{broke:1,r:3})+house(1300,470,1.3,"#6a5648",{broke:1})
 +fire(150,400,1.1,6)+fire(290,440,.8)+fire(560,390,1,-4)+fire(960,384,1.2,5)+fire(1070,436,.7)+fire(1340,372,1.3)+fire(1220,452,.8)+smoke(420,360,1.3,"#6a5a58")+smoke(1140,360,1.4,"#6a5a58")
 +land("M-90 560Q400 510 800 540Q1200 512 1600 556V740H-90Z","#94765e",7)+pa("M300 560l-14 -46M330 566l26 -40M1180 560l20 -50M1230 566l-10 -36","none",OL,8)
 +wash(700,540,330,140,"#ffc860",.75)+folk(640,616,1.62,"#8a7a5a",{sad:1,hat:1,eye:"green"})+folk(774,618,1.46,"#a85a4a",{sad:1,hair:"#5a3a34",eye:"amber"})+folk(876,620,1.04,"#6a8a9a",{sad:1,hat:2})+folk(990,616,1.56,"#5a6a5a",{sad:1,r:4,eye:"cyan"})+lamp(548,588),
// 4. 남은 쇠와 지혜를 모아 니유를 만든다
()=>wash(750,320,520,280,"#e8b85a",.6)+wash(750,560,640,80,"#8a6a4a",.5)+pa("M60 60H1440V600H60Z","none","#b89a78",5)+pa("M60 170H470M1030 170H1440M60 330H330M1170 330H1440","none","#c8ae8a",4)
 +g("translate(270 190) rotate(-3)",pa("M-130 -96H130V96H-130Z","#d6e2e2",OL,6)+el(0,-34,30,28,"none",OL,4)+pa("M-30 -42Q-54 -66 -50 -26M-28 -48Q0 -92 28 -48M30 -42Q54 -66 50 -26","none",OL,4)+ci(-50,-22,5,"#d03a3a",OL,3)+ci(50,-22,5,"#d03a3a",OL,3)+pa("M-30 0H30L40 62H-40ZM-30 6L-66 40M30 6L66 40M-92 -70H-60M-92 -54H-70M60 -70H96M70 -54H96M-100 70H-60","none",OL,4)+ci(-112,-80,5,"#d03a3a",OL,3)+ci(112,-80,5,"#d03a3a",OL,3))
 +gear(1210,150,64,10)+gear(1310,216,44,8,"#9a7a68")+gear(1108,232,36,8,"#c8a86a")+pa("M590 180Q490 190 486 300Q480 460 600 560M910 180Q1010 190 1016 300Q1022 460 900 560M620 130Q520 60 402 110","none",OL,17)+pa("M590 180Q490 190 486 300Q480 460 600 560M910 180Q1010 190 1016 300Q1022 460 900 560M620 130Q520 60 402 110","none","#c8785a",7)
 +land("M-90 590Q700 566 1600 590V740H-90Z","#9a7a5a",6)+caps(750,596,1.3,NEE_IN())
 +pa("M150 596L170 470H420L440 596M150 508H440","#a8805a",OL,7)+pa("M140 462H450V482H140Z","#c89a6a",OL,6)+art("max",220,462,.5)+pa("M300 462l10 -46h40l10 46Z","#c8d4d8",OL,5)+pa("M390 460V420M376 420H404","none",OL,8)
 +pa("M1010 600L1060 330M1090 600L1096 330M1020 540H1090M1034 470H1092M1046 400H1094","none",OL,9)+folk(1074,404,1.12,"#b0705a",{hair:"#5a3a34",eye:"amber",tool:pa("M-34 -34L-72 -52","none",OL,10)+pa("M-84 -66Q-70 -72 -66 -58Q-70 -46 -84 -48","none",OL,7)})
 +folk(520,614,1.3,"#8a9a5a",{d:-1,hat:1,eye:"green",tool:pa("M-34 -34L-60 -76","none",OL,9)+pa("M-82 -80L-46 -98L-40 -84L-74 -64Z","#a8a8a8",OL,5)})+folk(1226,614,1.34,"#5a6a7a",{eye:"cyan"})+folk(1330,618,.92,"#6a8a9a",{up:1,hat:2})+[[566,470],[592,424],[548,434]].map(([x,y])=>spark(x,y,16,"#ffd23a",3)).join(""),
// 5. 부서진 몸에서 새 몸으로 기억이 건너간다
()=>wash(300,470,360,150,"#8a6a78",.5)+wash(1080,330,420,280,"#8ac8c0",.55)+land("M-90 580Q360 540 760 580Q1120 560 1600 584V740H-90Z","#a8907a",6)
 +[1452,1316].map((x,i)=>caps(x,580-i*2,.5+i*.12,g("translate(0 -40) scale(1)",pa("M-34 -20Q-44 -110 0 -126Q44 -110 34 -20Z","#8a8078",OL,5)+ci(0,-160,46,"#8a8078",OL,5)),.55)).join("")
 +caps(1080,600,1.2,NEE_IN())+nee("down",330,604,330)+pa("M470 596l38 -26l-8 34ZM170 602l-34 -20l4 26ZM540 604l26 -10l4 16Z","#b8a898",OL,5)+pa("M120 560l-26 -60l22 14l4 -40l18 50Z","#8a7466",OL,5)
 +pa("M350 440C420 200 640 90 820 150C900 178 930 230 950 260","none","#d8a03a",26,'opacity=".35"')+pa("M350 440C420 200 640 90 820 150C900 178 930 230 950 260","none","#c8703a",5,'stroke-dasharray="4 20"')
 +[[372,372,20],[440,262,27],[540,176,36],[668,126,46],[806,146,36],[900,202,27]].map(([x,y,r],i)=>wash(x,y,r*1.9,r*1.9,"#ffd87a",.8)+ci(x,y,r,"#fff0c0",OL,5)+(i%2?pa(`M${x-r*.5} ${y}Q${x} ${y-r*.7} ${x+r*.5} ${y}Q${x} ${y+r*.6} ${x-r*.5} ${y}Z`,"#fff",OL,3)+ci(x,y,r*.2,"#d03a3a"):pa(`M${x-r*.36} ${y+r*.36}L${x+r*.4} ${y-r*.42}M${x-r*.4} ${y+r*.02}L${x} ${y+r*.42}`,"none","#a8503a",4))).join("")
 +folk(790,616,1.24,"#8a7a5a",{d:-1,up:1,hat:1,eye:"green"}),
// 6. 마왕의 성을 바라보는 니유
()=>wash(1060,190,480,260,"#c84a3a",.5)+wash(300,300,420,240,"#e8c070",.55)+ci(1070,140,116,"#fff0d0",OL,7)+ci(1070,140,64,"#d84a34",OL,6)+el(1070,140,15,44,OL)+ci(1046,114,12,"#fff")+pa("M940 120Q1070 10 1200 120","none",OL,12)+`<g transform="translate(264 176) scale(.76 .67)">`
 +pa("M850 520L866 330L846 330V296H862V312H878V296H894V312H910V330L900 400H960V250L940 250V206L970 206V224H990V206H1010V224H1030V206H1060L1040 250V360H1096V236L1070 236V190L1120 120L1170 190V236H1146V390H1210V318H1194V280H1212V298H1230V280H1248V318H1236L1256 520Z","#6a5058",OL,7)+[[990,300],[1120,276],[880,372],[1222,370],[1060,420]].map(([x,y])=>pa(`M${x-9} ${y+16}V${y-6}Q${x} ${y-18} ${x+9} ${y-6}V${y+16}Z`,"#ffb84a",OL,4)).join("")+pa("M1018 520V470Q1050 436 1082 470V520Z","#2a1a20",OL,6)+"</g>"
 +land("M620 540Q820 470 1060 512Q1300 480 1600 530V740H620Z","#8a6a60",6)+pa("M1050 522Q980 556 1010 584Q1040 612 900 650M1064 522Q1050 552 1096 580Q1150 616 1110 650","none",OL,4)+pine(760,540,.7,"#5a5a50")+pine(1300,540,.9,"#5a5a50")+pine(1400,552,1.1,"#5a5a50")
 +cloudy(760,330,1.3)+cloudy(1330,250,1.1)+mob("bat",830,250,.5,.3)+mob("bat",1330,200,.46,.8)+mob("bat",700,190,.36,1.2)+mob("guard",1190,606,.5,.2)+mob("horn",1010,612,.46,.6)+mob("laser",1320,612,.5,.3)
 +land("M-90 520Q120 470 300 486Q470 484 560 520L530 560L560 600L500 740H-90Z","#a8906a",7)+pa("M470 540l30 40M420 590l26 40M160 560l40 26M260 610l50 14","none",OL,4)+art("bush",70,530,.7)+nee("stand",330,506,400),
// 7. 시뮬레이션이 끝난 뒤: 땅 위에는 진짜 마왕군, 땅 밑 은신처에는 니유와 마을 눈까리들
()=>wash(760,130,760,190,"#c03a2e",.62)+wash(1120,90,280,150,"#f0a050",.55)+ci(1150,96,74,"#fff0d0",OL,6)+ci(1150,98,42,"#d84a34",OL,5)+el(1150,98,9,28,OL)+pa("M1062 78Q1150 6 1238 78","none",OL,10)
 +fire(150,262,.8,5)+fire(1370,262,.95,-4)+house(210,300,.8,"#8a4a3a",{broke:1})+house(1330,300,.85,"#6a5648",{broke:1})+mob("bat",330,150,.46,.3)+mob("bat",930,96,.42,.9)+mob("bat",90,130,.4,1.3)+mob("bat",1390,150,.42,.6)
 +land("M-90 300Q240 276 560 296Q900 280 1600 300V740H-90Z","#8a6a54",7)
 +mob("boss3b",760,300,.6,.4,-1,1,-1)+mob("knight",470,302,.62,.2,-1,1,-1)+mob("warrior",1010,302,.62,.5,-1,1,-1)+mob("archer",330,300,.52,.3,-1,1,-1)+mob("mage",600,302,.5,.8,-1,1,-1)+mob("assassin",1160,300,.52,.1,-1,1,-1)
 +[[120,420,16],[250,560,11],[1380,440,15],[1290,590,12],[90,560,9],[1430,560,9]].map(([x,y,r])=>el(x,y,r*1.5,r,"#6a5040",OL,4)).join("")+pa("M180 380q14 60 -8 110M1340 370q-16 50 6 100M260 400q10 30 2 60","none","#5a4034",6)
 +wash(750,520,430,120,"#ffcf6a",.85)+pa("M330 640V470Q330 400 410 400H1090Q1170 400 1170 470V640Z","#e8cc92",OL,9)+pa("M352 640V474Q354 422 414 422H1086Q1146 422 1148 474V640","none","#b08a5a",6)
 +pa("M1040 410V330M1096 410V330M1040 348H1096M1040 370H1096M1040 392H1096","none",OL,7)+pa("M1020 300H1116V330H1020Z","#8a94a8",OL,6)+pa("M1034 300l14 30M1062 300l14 30M1090 300l14 30","none",OL,5)
 +pa("M760 422V452","none",OL,5)+lamp(760,470)+nee("stand",740,634,188)+folk(560,634,.98,"#8a7a5a",{hat:1,eye:"green",d:-1})+folk(460,634,.8,"#a85a4a",{hair:"#5a3a34",eye:"amber",d:-1})+folk(930,634,.92,"#5a6a5a",{eye:"cyan"})+folk(1016,634,.66,"#6a8a9a",{hat:2}),
// 8. 엔딩: 마왕이 쓰러지고 하늘의 눈이 감긴다. 여섯째 장과 같은 자리에 해가 떠오른다
()=>wash(1060,300,560,260,"#f0b050",.7)+wash(300,300,460,260,"#f4d890",.7)+[...Array(15)].map((_,i)=>{const a=PI+(i+.5)*PI/15,r=i%2?300:350;return pa(`M${1085+cos(a)*226} ${506+sin(a)*226}L${1085+cos(a)*r} ${506+sin(a)*r}`,"none","#d8923a",i%2?5:8);}).join("")+ci(1085,506,200,"#ffd76a",OL,6)
 +pa("M900 130Q1070 214 1240 130Q1070 40 900 130Z","#e6bfa0",OL,7)+pa("M900 130Q1070 214 1240 130","none",OL,13)+[0,1,2,3,4,5,6].map(i=>{const u=i/3-1;return pa(`M${1070+u*136} ${170-u*u*28}l${u*26} ${34-abs(u)*8}`,"none",OL,8);}).join("")+cloudy(860,96,.8)+cloudy(1330,226,1)+cloudy(690,250,1.05)
 +`<g transform="translate(264 176) scale(.76 .67)">`+pa("M850 520L866 372L884 390L900 366V420H960V322L984 346L1002 300L1030 334L1040 372V420H1096V300L1112 322L1132 262L1150 300V390H1210V372L1226 356L1240 384L1256 520Z","#6a5058",OL,7)+pa("M1018 520V470Q1050 436 1082 470V520Z","#2a1a20",OL,6)+pa("M930 420l16 40l-10 30M1170 392l-12 44l16 30","none",OL,5)+pa("M790 520l22 -34l34 10l10 24ZM1270 520l14 -26l30 4l12 22Z","#6a5058",OL,6)+"</g>"+smoke(970,392,.7,"#8a7a78")+smoke(1150,372,.8,"#8a7a78")
 +land("M620 540Q820 470 1060 512Q1300 480 1600 530V740H620Z","#a89a68",6)+pa("M1050 522Q980 556 1010 584Q1040 612 900 650M1064 522Q1050 552 1096 580Q1150 616 1110 650","none",OL,4)+pine(760,540,.7)+pine(1300,540,.9)+pine(1400,552,1.1)
 +g("translate(1196 606) rotate(16)",pa("M-46 0V-44L-22 -22L0 -56L22 -22L46 -44V0Z","#ffc83a",OL,6)+ci(0,-14,7,"#d03a3a",OL,3))+pa("M1000 606l70 -14M1330 610l-52 -20M1330 610l8 -14","none",OL,8)
 +land("M-90 520Q120 470 300 486Q470 484 560 520L530 560L560 600L500 740H-90Z","#b8a878",7)+pa("M470 540l30 40M420 590l26 40M160 560l40 26M260 610l50 14","none",OL,4)+art("bush",70,530,.7)+nee("stand",330,506,400),
// 9. 엔딩: 마을을 다시 짓는다
()=>wash(1130,150,420,220,"#f4d080",.8)+ci(1180,130,84,"#ffe08a",OL,6)+[...Array(12)].map((_,i)=>{const a=i*PI/6;return pa(`M${1180+cos(a)*102} ${130+sin(a)*102}L${1180+cos(a)*(i%2?124:140)} ${130+sin(a)*(i%2?124:140)}`,"none","#d8923a",6);}).join("")+cloudy(940,110,1)+cloudy(330,120,1.15)
 +wash(300,420,380,140,"#8fa06a",.55)+land("M-90 470Q180 300 420 410Q600 300 830 420Q1080 320 1290 420Q1420 380 1600 430V740H-90Z","#b9c08a",5)+pine(110,410,.9)+pine(1420,410,1)
 +land("M-90 520Q340 460 760 506Q1140 548 1600 490V740H-90Z","#dcc894",6)+smoke(306,322,.9)+smoke(1262,352,.7)+house(260,500,1.15,"#b0623e")+house(1230,506,.95,"#7a7a58")
 // 짓고 있는 집: 기둥과 서까래, 반만 올린 지붕
 +g("translate(760 512) scale(1.5)",pa("M-66 0V-78H66V0Z","#ead9bc",OL,5)+pa("M-20 0V-40Q-4 -56 12 -40V0Z","#7a4c38",OL,4)+pa("M28 -52H52V-28H28Z","#cfe0e0",OL,4)+pa("M-86 -72L0 -150L86 -72M-52 -102V-78M-18 -132V-78M18 -132V-78M52 -102V-78M-70 -80H70","none",OL,12)+pa("M-86 -72L0 -150L86 -72M-52 -102V-78M-18 -132V-78M18 -132V-78M52 -102V-78M-70 -80H70","none","#c89a6a",6)+pa("M-98 -66L-2 -154L10 -140L-20 -112L-4 -96L-46 -62Z","#b0623e",OL,5)+pa("M-74 -72l44 -42M-52 -64l44 -42","none",OL,3))
 +pa("M944 522L872 316M984 522L908 306M956 480L936 494M940 440H966M924 398H950M910 356H936","none",OL,9)
 +folk(884,366,.98,"#b0705a",{hair:"#5a3a34",eye:"amber",tool:pa("M-34 -34L-64 -78","none",OL,9)+pa("M-86 -82L-50 -100L-44 -86L-78 -66Z","#a8a8a8",OL,5)})
 +folk(500,606,1.24,"#8a9a5a",{d:-1,hat:1,eye:"green",joy:1})+pa("M560 566L720 540","none",OL,24)+pa("M560 566L720 540","none","#c89a6a",14)+folk(748,612,1.14,"#5a6a5a",{eye:"cyan"})
 +folk(1060,614,.84,"#6a8a9a",{hat:2,joy:1,up:1})+pa("M1130 612h120l-10 -34h-100ZM1150 578l8 -26h70l8 26","#c89a6a",OL,6)+art("bush",120,560,.6)+art("fence",1390,584,.8)+art("bush",330,560,.5)
 +[[596,470],[640,452],[826,300]].map(([x,y])=>spark(x,y,15,"#ffd23a",3)).join(""),
// 10. 엔딩: 돌아온 니유를 맞는 마을
()=>wash(620,200,560,260,"#f4cc78",.85)+wash(1100,300,460,240,"#f4e0a8",.6)+ci(690,150,96,"#ffe08a",OL,6)+pa("M640 146Q660 124 680 146M702 146Q722 124 742 146","none",OL,7)+pa("M658 176Q690 206 722 176","none",OL,6)+[...Array(16)].map((_,i)=>{const a=i*PI/8;return pa(`M${690+cos(a)*116} ${150+sin(a)*116}L${690+cos(a)*(i%2?138:156)} ${150+sin(a)*(i%2?138:156)}`,"none","#d8923a",7);}).join("")+cloudy(1010,130,1.1)+cloudy(1290,200,.9)+cloudy(140,300,.8)
 +wash(300,440,380,120,"#8fa06a",.5)+land("M-90 480Q180 380 420 440Q640 350 870 430Q1100 330 1300 420Q1420 390 1600 430V740H-90Z","#b9c08a",5)+pine(700,430,.8)+pine(1410,410,1.1)+pine(90,470,.8)
 +land("M-90 540Q340 500 760 520Q1140 540 1600 500V740H-90Z","#dcc894",6)+smoke(906,330,.8)+smoke(1236,330,.9)+house(870,506,1.05,"#a8503a")+house(1190,508,1.2,"#b0623e")
 // 깃발 줄
 +pa("M742 404Q880 470 1040 380Q1200 450 1420 356","none",OL,5)+[[800,428],[866,434],[932,424],[994,402],[1090,398],[1160,408],[1232,404],[1300,392],[1364,374]].map(([x,y],i)=>pa(`M${x-15} ${y-3}L${x+15} ${y-5}L${x+1} ${y+30}Z`,["#d8503a","#e8b83a","#6a9aa8","#8aa05a"][i%4],OL,4)).join("")
 +nee("wake",430,618,372)+pa("M250 600l-34 8M268 560l-40 2M258 520l-30 -4","none",OL,5)
 +folk(700,612,.94,"#6a8a9a",{hat:2,joy:1,up:1})+folk(880,612,1.34,"#8a9a5a",{hat:1,eye:"green",joy:1,up:1})+folk(1056,616,1.26,"#b0705a",{hair:"#6a4a3a",eye:"amber",joy:1})+folk(1206,614,1.22,"#5a6a5a",{eye:"cyan",joy:1,up:1})+folk(1346,616,1.06,"#a8885a",{joy:1,hat:1})+art("bush",120,566,.6)+art("shroom",590,620,.34)
 +[[600,330,"#d8503a"],[660,250,"#e8b83a"],[560,420,"#6a9aa8"],[770,280,"#8aa05a"],[1000,270,"#d8503a"],[1100,240,"#6a9aa8"],[1330,300,"#e8b83a"],[640,470,"#8aa05a"]].map(([x,y,c],i)=>g(`translate(${x} ${y}) rotate(${i*37})`,pa("M-9 -6H9V6H-9Z",c,OL,3))).join(""),
];
// 엔딩 뒤 준비 장소에 나와 있는 눈까리들(rooms/villager.gd). 보통 · 눈 감음 · 반가움
const LOOKS=[{},{shut:1},{joy:1,up:1}];
const PEOPLE={hat:["#8a9a5a",{hat:1,eye:"green"}],hood:["#b0705a",{hair:"#6a4a3a",eye:"amber"}],kid:["#6a8a9a",{hat:2}],smith:["#5a6a7a",{eye:"cyan"}]};

'''
def ink(im,seed):
    """흰 바탕에 그린 그림 → 종이에 곱할 그림(흰색이면 종이 그대로)"""
    r=np.random.default_rng(seed); h,w=im.shape[:2]
    def noise(s,a=1.0):
        n=cv2.GaussianBlur(r.standard_normal((h,w)).astype(np.float32),(0,0),s); return n/n.std()*a
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
    im=cv2.remap(im,xx+noise(14,2.2)+noise(4,.7),yy+noise(14,2.2)+noise(4,.7),cv2.INTER_LINEAR,borderValue=(255,255,255)).astype(np.float32)/255   # 손이 떨린 선
    L=im@np.float32([.3,.59,.11]); line=np.clip((.34-L)/.2,0,1)                       # 먹선
    fill=np.clip(L,.3,1); tint=im/np.maximum(L,.06)[...,None]; red=np.clip((im[...,0]-np.maximum(im[...,1],im[...,2])*1.35)*3,0,1)[...,None]
    tint=np.clip(1+(tint-1)*(.56+.34*red),.3,1.6)
    dens=(1-fill)*(1+.22*noise(26)+.10*noise(1.1))                                  # 물감이 고인 얼룩과 종이 결
    edge=cv2.GaussianBlur(fill,(0,0),7)-fill; dens+=np.clip(edge,0,.2)*.5
    c=np.float32([.70,.40,.22]); o=np.exp(-np.clip(dens,0,2)[...,None]*1.25*(1.32-c*.75))*tint*np.float32([1.02,.985,.94]); o=np.where(fill[...,None]>.985,1,o)
    dark=cv2.GaussianBlur(1-L,(0,0),9)                                             # 어두운 곳에는 빗금
    for k,(a,th) in enumerate(((.72,.44),(-.72,.6))):
        q=np.sin((xx*np.cos(a)+yy*np.sin(a)+noise(9,1.6))*2*np.pi/8.5); s=np.clip((q-.52)*3.2,0,1)*np.clip((dark-th)*4,0,1)*(.7+.3*np.clip(noise(5)*.6+.5,0,1)); o*=1-s[...,None]*np.float32([.42,.5,.55])
    dry=np.clip(.93+.14*noise(1.3)+.12*noise(5),.45,1)*line; o=o*(1-dry[...,None])+np.float32([.17,.09,.075])*dry[...,None]
    ex=np.minimum(xx,w-xx)/w; ey=np.minimum(yy,h-yy)/h; m=np.clip((np.minimum(ex*1.05,ey*.62)+noise(22,.011)+noise(6,.004)-.012)/.045,0,1); m=m*m*(3-2*m)   # 가장자리는 붓이 스치듯 사라진다
    return np.clip(1+(o-1)*m[...,None],0,1)
def paper(w,h):
    """가로로 이어지는 두루마리 종이. 위아래는 닳고 찢긴 테두리"""
    r=np.random.default_rng(4)
    def noise(s,t=None,a=1.0):
        n=np.fft.irfft2(np.fft.rfft2(r.standard_normal((h,w)))*np.exp(-2*np.pi**2*((np.fft.fftfreq(h)[:,None]*(t or s))**2+(np.fft.rfftfreq(w)[None]*s)**2)),(h,w)); return (n/n.std()*a).astype(np.float32)
    v=.0+noise(90,60,.030)+noise(24,24,.018)+noise(3,3,.010)+noise(.7,.7,.012)+noise(30,.8,.012)+noise(.8,22,.010)
    c=np.float32([.905,.805,.615])*(1+v[...,None]*np.float32([.9,1.05,1.5]))
    f=np.zeros((h,w),np.float32)
    for _ in range(900):                                                            # 섬유
        x,y,a,l=r.uniform(0,w),r.uniform(0,h),r.uniform(0,np.pi),r.uniform(8,34); p=np.int32([[x+np.cos(a+q*r.uniform(-.5,.5))*l*q,y+np.sin(a)*l*q] for q in np.linspace(0,1,6)]); cv2.polylines(f,[p],False,float(r.uniform(-1,1)),1,cv2.LINE_AA)
    c*=1+.055*f[...,None]
    for _ in range(16):                                                             # 오래된 얼룩
        x,y,q=r.uniform(120,w-120),r.uniform(60,h-60),r.uniform(26,90); g=np.hypot(np.arange(w)[None]-x,(np.arange(h)[:,None]-y)*1.1)/q+noise(16,16,.07); s=np.exp(-((g-1)/.07)**2)*.05+np.clip(1-g,0,1)**.3*.028; c*=1-s[...,None].astype(np.float32)*np.float32([.8,1,1.5])
    y=np.arange(h,dtype=np.float32)[:,None]; e=np.minimum(y,h-1-y); q=noise(40,3)*5+noise(9,3)*3+noise(2,2)*1.6; d=e-13-q
    c*=1-(np.exp(-np.clip(d,0,None)/26)*.42+np.exp(-np.clip(d,0,None)/110)*.16)[...,None]*np.float32([.75,1,1.25])
    for k,t in ((34,3.2),(43,1.2)):                                                 # 위아래 두 줄 테두리
        s=np.exp(-((e-k+noise(60,60,.7))/t)**4)*np.clip(.62+.2*noise(3),0,1); c*=1-s[...,None]*np.float32([.55,.72,.76])
    a=np.clip(d/1.8,0,1); return np.dstack([np.clip(c,0,1),a])
save=lambda n,a:Image.fromarray((np.clip(a,0,1)*255+.5).astype(np.uint8)).save(f"{out}/{n}.png",optimize=True)
only=sys.argv[2:]
with sync_playwright() as p:
    b=p.chromium.launch(args=["--use-angle=d3d11","--enable-gpu","--ignore-gpu-blocklist"]); g=b.new_page(); g.goto("file:///"+os.path.join(here,"..","neeyu","미리보기.html").replace("\\","/")+"#capture"); g.evaluate("ready"); nee={}
    for n,a,t in (("stand","idle",.2),("sleep","idle",53.5/60),("down","down",1.1),("wake","idle",.2)):
        s=g.evaluate("([a,t,bare])=>{P.set(a);P.t=t;if(bare)ANIMS[a].alt={};P.pose(0);P.view=[-1000,-560,2660,1900];$('gl').width=2660;$('gl').height=1900;P.draw({});return $('gl').toDataURL();}",[a,t,n in ("sleep","wake")]); im=Image.open(io.BytesIO(base64.b64decode(s.split(",")[1]))).convert("RGBA"); x0,y0,x1,y1=im.getchannel("A").point(lambda v:255*(v>30)).getbbox(); im=im.crop((x0,y0,x1,y1)); im=im.transpose(Image.FLIP_LEFT_RIGHT); k=900/max(im.size); im=im.resize((int(im.width*k),int(im.height*k)),Image.LANCZOS); q=io.BytesIO(); im.save(q,"PNG"); n in ("sleep","wake") and (not only or "wake" in only) and im.save(f"{out}/{n}.png"); nee[n]=dict(src="data:image/png;base64,"+base64.b64encode(q.getvalue()).decode(),w=im.width,h=im.height,cx=im.width/2,foot=im.height,tall=im.height)
    import json
    v=b.new_page(viewport={"width":W,"height":H}); v.on("pageerror",lambda e:print("오류",e)); v.set_content(f"<body style='margin:0;background:#fff'></body><script>{JS}\nconst NEE={json.dumps(nee)};const NEE_IN=()=>nee('sleep',0,-52,300);</script>")
    for i in range(10):
        if only and str(i+1) not in only: continue
        v.evaluate("i=>{document.body.innerHTML=`<svg width=1500 height=640 viewBox='0 0 1500 640' style='display:block'>${DEFS}<defs><filter id='soft' x='-60%' y='-60%' width='220%' height='220%'><feGaussianBlur stdDeviation='34'/></filter></defs><g transform='translate(45 14) scale(.94)'>${SCENES[i]()}</g></svg>`}",i); v.wait_for_timeout(150)
        raw=np.array(Image.open(io.BytesIO(v.screenshot())).convert("RGB")); save(f"tale{i+1}",ink(raw,i+7))
    if not only or "folk" in only:
        v.set_viewport_size({"width":600,"height":200})
        for who in ("hat","hood","kid","smith"):                                     # 세 모습을 나란히. 한 칸 200×200, 발은 아래에서 12
            v.evaluate("n=>{const [c,o]=PEOPLE[n];document.body.style.background='transparent';document.body.innerHTML=`<svg width=600 height=200 viewBox='0 0 600 200' style='display:block'>${DEFS}${LOOKS.map((l,i)=>folk(100+i*200,188,1.12,c,{...o,...l})).join('')}</svg>`}",who); v.wait_for_timeout(60)
            v.screenshot(path=os.path.join(sys.argv[1],"world","art",f"folk_{who}.png"),omit_background=True)
    b.close()
if not only or "paper" in only: save("paper",paper(2048,860))
if not only or "grain" in only:                                                     # 먹이 번지는 얼룩(가로세로로 이어진다)
    r=np.random.default_rng(9); fr=np.hypot(np.fft.fftfreq(256)[:,None],np.fft.rfftfreq(256)[None])
    def spot(s): n=np.fft.irfft2(np.fft.rfft2(r.standard_normal((256,256)))*np.exp(-2*np.pi**2*fr**2*s*s),(256,256)); return np.argsort(np.argsort(n.ravel())).reshape(256,256)/65535
    save("grain",np.dstack([spot(9),spot(4),spot(2)]))
print("두루마리",sorted(os.listdir(out)))
