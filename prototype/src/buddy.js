/* ===== Ponumika V5 · buddy: xkcd-style stick figures, pose-keyframed per activity ===== */
var BDK={},BDI="#2b3a42";
function bdn(v){return String(v).replace(/[^\w]/g,function(c){return c=="-"?"m":c=="."?"p":"_"})}
function bdh(s){var h=5381,i;for(i=0;i<s.length;i++)h=((h<<5)+h+s.charCodeAt(i))|0;return(h>>>0).toString(36)}
var BDT={rs:function(v){return"transform:"+v},r:function(v){return"transform:rotate("+v+"deg)"},y:function(v){return"transform:translateY("+v+"px)"},x:function(v){return"transform:translateX("+v+"px)"},s:function(v){return"transform:scale("+v+")"},sx:function(v){return"transform:scaleX("+v+")"},t:function(v){return typeof v=="string"?"transform:translate("+v+")":"transform:translate("+v[0]+"px,"+v[1]+"px)"},o:function(v){return"opacity:"+v}};
/* two-value alternating animation (props, sparkles) */
function bdk(kind,a,b){var n="k"+kind+bdn(a)+"_"+bdn(b);if(!BDK[n])BDK[n]="@keyframes "+n+"{from{"+BDT[kind](a)+"}to{"+BDT[kind](b)+"}}";return n}
function AN(kind,a,b,dur,delay,org,lin){return"transform-origin:"+(org||"0px 0px")+";animation:"+bdk(kind,a,b)+" "+dur+"s "+(lin?"linear infinite":"ease-in-out infinite alternate")+";animation-delay:-"+(delay||0)+"s;"}
/* multi-stop looping animation: vals[0] is the first and last pose */
function ANK(kind,vals,dur,org,lin,pc){var n="q"+bdh(kind+JSON.stringify(vals)+(pc?JSON.stringify(pc):"")),N=vals.length-1;
 if(!BDK[n])BDK[n]="@keyframes "+n+"{"+vals.map(function(v,i){return(pc?pc[i]:Math.round(i/N*1000)/10)+"%{"+BDT[kind](v)+"}"}).join("")+"}";
 return"transform-origin:"+(org||"0px 0px")+";animation:"+n+" "+dur+"s "+(lin?"linear":"ease-in-out")+" infinite;"}
function ANP(kind,pairs,dur,org,lin){var tf=lin===true?"linear":(typeof lin=="string"?lin:"ease-in-out");var n="p"+bdh(kind+JSON.stringify(pairs));if(!BDK[n])BDK[n]="@keyframes "+n+"{"+pairs.map(function(q){return q[0]+"%{"+BDT[kind](q[1])+(q[2]?";animation-timing-function:"+q[2]:"")+"}"}).join("")+"}";return"transform-origin:"+(org||"0px 0px")+";animation:"+n+" "+dur+"s "+tf+" infinite;"}
function bdWrap(v){return v.concat([v[0]])}
/* a value for a joint: number, old [base,[from,to,dur,delay]] form, or {v,d,lin} */
function bdJ(v,org){if(v==null)return"";if(typeof v=="number")return v?"transform-origin:"+org+";transform:rotate("+v+"deg);":"";
 if(v.v)return ANK("r",v.v,v.d,org,v.lin,v.p);
 var a=v[1];return(v[0]?"transform:rotate("+v[0]+"deg);":"")+(a?AN("r",a[0],a[1],a[2],a[3],org):"")}
function bdSegm(cx,cy,len,v,child){return'<g style="'+bdJ(v,cx+"px "+cy+"px")+'"><line x1="'+cx+'" y1="'+cy+'" x2="'+cx+'" y2="'+(cy+len)+'"/>'+(child||"")+'</g>'}
function bdLimb(s,k,sx,sy,l1,l2,hp){return bdSegm(sx,sy,l1,s[k[0]],bdSegm(sx,sy+l1,l2,s[k[1]],hp))}
/* two-bone inverse kinematics. Angles follow the figure's convention: rotate(theta) applied to a limb hanging straight down. */
function bdAng(vx,vy){return Math.atan2(-vx,vy)*180/Math.PI}
function bdWr(x){return((x+540)%360)-180}
function ik2(hx,hy,fx,fy,l1,l2,px,py){var dx=fx-hx,dy=fy-hy,d=Math.max(.5,Math.min(Math.sqrt(dx*dx+dy*dy),l1+l2-.01)),b=Math.atan2(dy,dx),a=Math.acos(Math.max(-1,Math.min(1,(l1*l1+d*d-l2*l2)/(2*l1*d)))),o1=b+a,o2=b-a,
 s1=Math.cos(o1)*px+Math.sin(o1)*py,s2=Math.cos(o2)*px+Math.sin(o2)*py,th=s1>=s2?o1:o2,kx=hx+l1*Math.cos(th),ky=hy+l1*Math.sin(th),t2=Math.atan2(fy-ky,fx-kx);
 var A=bdAng(Math.cos(th),Math.sin(th)),B=bdAng(Math.cos(t2),Math.sin(t2));return[A,bdWr(B-A)]}
/* leg: hip is (80,80) in body space; foot target in body space; knee leans toward (px,py) */
function leg(fx,fy,px,py){return ik2(80,80,fx,fy,20,20,px==null?1:px,py==null?-.3:py)}
/* arm: torso leaned by ub (degrees), hand target in body space; elbow leans toward (px,py) */
function arm(ub,hx,hy,px,py){var u=ub*Math.PI/180,sx=80+30*Math.sin(u),sy=80-30*Math.cos(u),r=ik2(sx,sy,hx,hy,16,15,px==null?0:px,py==null?1:py);return[bdWr(r[0]-ub),r[1]]}
var PD={aL:10,aR:-10,fL:0,fR:0,lL:6,lR:-6,sL:0,sR:0,ub:0,hd:0,bx:0,by:0};
function mir(p){var q={},k;for(k in p)q[k]=p[k];[["aL","aR"],["fL","fR"],["lL","lR"],["sL","sR"]].forEach(function(x){q[x[0]]=p[x[1]];q[x[1]]=p[x[0]]});return q}
/* poses (equal time steps, looping) -> spec fields with keyframed joints */
function PK(poses,dur,lin,pc){var s={},keys=Object.keys(PD),any=false;
 keys.forEach(function(k){var v=poses.map(function(p){return p[k]==null?PD[k]:p[k]}),same=v.every(function(x){return x==v[0]});s[k]=same?v[0]:{v:bdWrap(v),d:dur,lin:lin,p:pc}});
 var bx=s.bx,by=s.by;if(typeof bx=="number"&&typeof by=="number"){s.dy=by;s.dx=bx;s.bt=null}else{s.bt={v:bdWrap(poses.map(function(p){return[p.bx||0,p.by||0]})),d:dur,lin:lin,p:pc}}
 return s}
function sx(vals){return bdWrap(vals)}
function bdLift(h){return h}
function bdTint(h){var m=/^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(h);if(!m)return"#9ab";var f=function(v){return Math.round(parseInt(v,16)*.55+255*.45)};return"#"+[m[1],m[2],m[3]].map(function(v){return("0"+f(v).toString(16)).slice(-2)}).join("")}
function bdFig(s,col){
 var T=BDI,face=s.face||"",fw=face=="fwd",ey=fw?'<circle cx="84" cy="26" r="1.8" stroke="none" fill="'+T+'"/><circle cx="91" cy="26" r="1.8" stroke="none" fill="'+T+'"/>':face=="sleep"||face=="calm"?'<path d="M72 27q3 2.6 6 0M82 27q3 2.6 6 0" fill="none" stroke="'+T+'" stroke-width="1.6" stroke-linecap="round"/>':'<circle cx="75" cy="26" r="1.7" stroke="none" fill="'+T+'" style="transform-origin:75px 26px;animation:bdblink 4s infinite"/><circle cx="85" cy="26" r="1.7" stroke="none" fill="'+T+'" style="transform-origin:85px 26px;animation:bdblink 4s infinite"/>',
 mo=fw?'<path d="M82 32q5 4.5 10 0" fill="none" stroke-width="1.7" stroke-linecap="round"/>':face=="sleep"?'<path d="M77 33h6" stroke-width="1.6"/>':face=="focus"?'<path d="M76.5 32.5q3.5 2.6 7 0" fill="none" stroke-width="1.6" stroke-linecap="round"/><path d="M71.5 21.2h6M82.5 21.2h6" stroke-width="1.5" stroke-linecap="round"/>':'<path d="M74.5 31.5q5.5 5.5 11 0" fill="none" stroke-width="1.7" stroke-linecap="round"/>',
 hs=s.hd!=null?bdJ(s.hd,"80px 40px"):(s.head?AN("r",s.head[0],s.head[1],s.head[2],s.head[3],"80px 40px"):""),
 head='<g style="'+hs+'"><circle cx="80" cy="28" r="12.5" fill="#fff" stroke="'+T+'" stroke-width="2.6"/>'+'<g style="'+(s.fv||"")+'">'+(BDNF?"":ey+mo)+'</g>'+(s.hat||"")+'</g>',
 ub0=s.ub!=null?bdJ(s.ub,"80px 80px"):"",
 up='<g style="'+ub0+'"><g style="'+(s.br?AN("s",s.br[0],s.br[1],s.br[2],0,"80px 80px"):"")+'"><line x1="80" y1="40.5" x2="80" y2="80"/>'+bdLimb(s,["aL","fL"],80,50,16,15,s.hL)+bdLimb(s,["aR","fR"],80,50,16,15,s.hR)+head+'</g></g>',
 lg=s.nolegs?"":bdLimb(s,["lL","sL"],80,80,20,20)+bdLimb(s,["lR","sR"],80,80,20,20),
 bob=s.bt?ANK("t",s.bt.v,s.bt.d,"0px 0px",s.bt.lin,s.bt.p):(s.bob?AN("y",0,s.bob[0],s.bob[1],0):""),
 body='<g transform="translate('+(s.dx||0)+' '+(s.dy||0)+')'+(s.sc?' translate(80 80) scale('+s.sc+') translate(-80 -80)':'')+'"><g style="'+bob+'">'+(s.fl?'<g transform="rotate('+s.fl+' 80 80)">':'<g>')+lg+up+'</g></g></g>';
 return'<defs><filter id="bdwob" x="-5%" y="-5%" width="110%" height="110%"><feTurbulence type="fractalNoise" baseFrequency=".035" numOctaves="2" seed="7" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="2.4"/></filter></defs><g filter="url(#bdwob)" fill="none" stroke="'+T+'" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">'+(s.bg||"")+body+(s.fg||"")+'</g>'}
function bdGlove(c){return'<circle cx="80" cy="82" r="6" fill="'+c+'" stroke="'+BDI+'" stroke-width="1.8"/>'}
function bdDb(c){return'<g stroke-width="2.1"><line x1="73" y1="82" x2="87" y2="82"/><rect x="70" y="77" width="5" height="10" rx="1.5" fill="'+c+'" stroke-width="1.5"/><rect x="85" y="77" width="5" height="10" rx="1.5" fill="'+c+'" stroke-width="1.5"/></g>'}
function bdGround(dur,col){return'<g style="'+AN("x",0,-24,dur,0,"0px 0px",1)+'" stroke="'+col+'" stroke-width="2.1" opacity=".55"><path d="M0 123h14M28 123h14M56 123h14M84 123h14M112 123h14M140 123h14M168 123h14"/></g>'}
function bdSpark(x,y,d,c){return'<path d="M'+x+' '+(y-5)+'v10M'+(x-5)+' '+y+'h10" stroke="'+c+'" stroke-width="1.6" style="'+AN("o",0,1,1.2,d,x+"px "+y+"px")+'"/>'}
function bdFloor(y){return'<path d="M10 '+y+'h140" stroke-width="1.6" opacity=".5"/>'}
/* a held tool that slides with the hands: sweep poses for clean and yard */
function bdSweep(m,ub,hy,dur,legs){var P=[],i,x=[-m,m];for(i=0;i<2;i++){var a=arm(ub,100+x[i],hy,0,1),l=legs?legs[i]:{};P.push({ub:ub,aL:a[0],fL:a[1],aR:a[0],fR:a[1],lL:l.l||6,lR:l.r||-6,sL:l.sl||0,sR:l.sr||0})}return PK(P,dur)}
/* two hands stay on a slanted handle (95,62)->(108,116) that slides sideways by +/-m; sg gives the direction of the first stroke */
function bdTool(m,ub,yU,yL,dur,legs,sg){var P=[],i;for(i=0;i<2;i++){var dx=(i?m:-m)*sg,hx=function(y){return 105+(y-62)*13/54+dx},a=arm(ub,hx(yU),yU,0,1),b=arm(ub,hx(yL),yL,0,1),l=legs?legs[i]:{};P.push({ub:ub,aL:a[0],fL:a[1],aR:b[0],fR:b[1],lL:l.l||6,lR:l.r||-6,sL:l.sl||0,sR:l.sr||0})}return PK(P,dur)}
var BUD={
str:function(c){var P=[{aL:6,fL:-4,aR:-6,fR:-4},{aL:6,fL:-75,aR:-6,fR:-75},{aL:6,fL:-148,aR:-6,fR:-148},{aL:6,fL:-75,aR:-6,fR:-75}];
 var s=PK(P,2.4);s.hL=bdDb(c);s.hR=bdDb(c);s.face="open";s.bg='<rect x="24" y="119" width="112" height="4" rx="2" fill="'+c+'" stroke-width="1.5"/>';
 var dr=function(x,y,d){return'<g transform="translate('+x+' '+y+')"><path d="M0 -4Q3.2 1 0 3.4Q-3.2 1 0 -4z" fill="#8fd6ff" stroke="#3b9ad6" stroke-width="1" style="'+ANP("rs",[[0,"translate(0px,0px) scale(.6);opacity:0"],[15,"translate(0px,3px) scale(1);opacity:1"],[80,"translate(1px,17px) scale(1);opacity:.9"],[100,"translate(1px,22px) scale(.8);opacity:0"]],1.8,"0px 0px",true)+'animation-delay:-'+d+'s"/></g>'};
 s.fg=dr(64,22,0)+dr(97,18,.6)+dr(99,30,1.2);return s},
run:function(c){var A={aL:34,fL:-95,aR:-60,fR:-85,lL:-42,sL:12,lR:28,sR:75,ub:11,by:0},B={aL:-6,fL:-95,aR:-12,fR:-95,lL:-6,sL:8,lR:-58,sR:105,ub:11,by:-5};
 var s=PK([A,B,mir(A),mir(B)],.72,1);s.face="open";s.bg=bdGround(.5,c)+'<g stroke="'+c+'" stroke-width="2" style="'+AN("x",0,-10,.35,0,"0px 0px",1)+'" opacity=".6"><path d="M16 50h18M10 66h22M20 82h16"/></g>';return s},
walk:function(c){var A={aL:22,fL:-8,aR:-26,fR:-20,lL:-24,sL:3,lR:20,sR:22,ub:2,by:0},B={aL:0,fL:-8,aR:0,fR:-10,lL:-3,sL:2,lR:-16,sR:40,ub:2,by:-2};
 var s=PK([A,B,mir(A),mir(B)],1.5,1);s.bg=bdGround(1.6,c)+'<circle cx="132" cy="22" r="9" fill="#ffd27a" stroke="none" style="'+AN("s",.92,1.08,2,0,"132px 22px")+'"/>';return s},
cyc:function(c){var P=[],i,ub=30,bb=[82,100],hb=[110,72],ar=arm(ub,hb[0],hb[1]-6,0,1);
 for(i=0;i<8;i++){var p=(i*45-90)*Math.PI/180,r=leg(bb[0]+10*Math.cos(p),bb[1]+10*Math.sin(p),1,-.4),l=leg(bb[0]+10*Math.cos(p+Math.PI),bb[1]+10*Math.sin(p+Math.PI),1,-.4);P.push({lR:r[0],sR:r[1],lL:l[0],sL:l[1],ub:ub,aL:ar[0],fL:ar[1],aR:ar[0],fR:ar[1],by:(i%2?-.6:0)})}
 var s=PK(P,1.2,1),w=function(x){return'<g style="'+AN("r",0,360,.7,0,x+"px 106px",1)+'"><circle cx="'+x+'" cy="106" r="20" stroke="'+c+'" stroke-width="2.4"/><path d="M'+x+' 86v40M'+(x-20)+' 106h40M'+(x-14)+' 92l28 28M'+(x+14)+' 92l-28 28" stroke-width="1"/><circle cx="'+x+'" cy="106" r="2.4" fill="#fff" stroke-width="1.5"/></g>'};
 s.dy=6;s.bg=w(52)+w(118)+'<g stroke-width="2.4"><path d="M52 106H82M52 106L74 86M82 106L74 86M74 86L112 82M82 106L112 82M112 82L118 106M112 82L114 72M109 72h9M64 83h17" /></g><circle cx="82" cy="106" r="5" stroke-width="1.6"/><g style="'+AN("r",0,360,1.2,0,"82px 106px",1)+'"><path d="M82 96v20" stroke-width="2.2"/><rect x="78" y="94" width="8" height="3" fill="#fff" stroke-width="1.4"/><rect x="78" y="115" width="8" height="3" fill="#fff" stroke-width="1.4"/></g>'+bdGround(.5,c);return s},
row:function(c){var dy=26,pl=[112,102],ik=function(bx,ub,hx,hy){var l=leg(pl[0]-bx,pl[1]-dy,0,-1),a=arm(ub,hx-bx,hy-dy,0,1);return{bx:bx,ub:ub,lL:l[0],sL:l[1],lR:l[0],sR:l[1],aL:a[0],fL:a[1],aR:a[0],fR:a[1]}},
 /* 20 strokes/min = 3.0 s per stroke; drive about 1.0 s (33%), recovery about 2.0 s (67%): the 1:2 drive:recovery ratio coaches teach. Drive = legs, body, arms; recovery = arms, body, legs */
 /* bx limits the hip so the thigh never swings past the torso: thigh angle stays at or ahead of the trunk lean */
 K=[[0,8,26,134,88],[11,0,24,122,88],[22,-8,-2,100,88],[33,-8,-18,86,88],[41,-7,-12,98,88],[58,3,20,120,88],[82,7,26,131,88],[94,8,26,134,88]],
 P=K.map(function(k){return ik(k[1],k[2],k[3],k[4])}),pc=K.map(function(k){return k[0]}).concat([100]),hxs=K.map(function(k){return k[3]}),
 s=PK(P,3,1,pc),lab=function(t1,t2,a,b){return'<g style="'+ANP("o",[[0,0],[a-.01,0],[a,1],[b,1],[b+.01,0],[100,0]],3,"0px 0px",true)+'"><text x="6" y="13" font-size="11" font-weight="700" fill="'+BDI+'" stroke="none">'+t1+'</text><text x="6" y="24" font-size="8" fill="'+BDI+'" stroke="none" opacity=".8">'+t2+'</text></g>'};
 s.dy=dy;s.face="fwd";s.bg='<path d="M24 114h116" stroke-width="2"/><path d="M110 98v16" stroke-width="2.4"/><circle cx="146" cy="98" r="12" stroke="'+c+'" stroke-width="2.2" fill="'+c+'" fill-opacity=".35" style="'+ANK("r",[0,420,720],3,"146px 98px",1,[0,33,100])+'"/><line x1="146" y1="88" x2="86" y2="88" stroke-width="1.4" style="'+ANK("sx",bdWrap(hxs.map(function(x){return(146-x)/60})),3,"146px 88px",1,pc)+'"/>';
 s.fg='<rect x="62" y="108" width="30" height="4" rx="2" fill="'+c+'" stroke-width="1.5" style="'+ANK("x",bdWrap(K.map(function(k){return k[1]})),3,"0px 0px",1,pc)+'"/>'+
  '<g font-family="Comic Sans MS,Chalkboard SE,Segoe Print,cursive">'+lab("Catch","legs ready, arms straight",0,3)+lab("Drive","legs → body → arms",3,31)+lab("Finish","hands to ribs, legs flat",31,42)+lab("Recovery","arms → body → legs",42,93)+lab("Catch","legs ready, arms straight",93,99.9)+'<text x="6" y="36" font-size="7" fill="'+BDI+'" stroke="none" opacity=".65">20 strokes/min · drive : recovery ≈ 1 : 2</text></g>';return s},
swim:function(c){var T=[[0,10,-5],[12,38,47],[28,80,70],[44,130,45],[54,165,8],[62,205,10],[70,255,10],[78,285,65],[86,325,60],[94,352,15],[100,370,-5]],
 /* front crawl: bent-elbow pull, high-elbow recovery, breathing every 3rd stroke, alternating sides. 2.4 s per arm stroke, 7.2 s loop = 6 arm strokes */
 f=function(t){var k=Math.floor(t/2.4),p=(t/2.4-k)*100,i=0;while(i<T.length-2&&p>T[i+1][0])i++;var a=T[i],b=T[i+1],u=(p-a[0])/(b[0]-a[0]);return[a[1]+(b[1]-a[1])*u+360*k,a[2]+(b[2]-a[2])*u]},
 tr=function(t,a,b){return t<a-.25||t>b+.25?0:t<a?(t-(a-.25))/.25:t>b?1-(t-b)/.25:1},
 AL=[],FL=[],AR=[],FR=[],HD=[],FV=[],i,t,l,r;
 for(i=0;i<=72;i++){t=i/10;l=f(t);r=f(t-1.2);AL.push(Math.round((l[0]+180)*10)/10);FL.push(Math.round(l[1]*10)/10);AR.push(Math.round((r[0]+180)*10)/10);FR.push(Math.round(r[1]*10)/10);
  HD.push(Math.round(-36*Math.max(tr(t,1.4,2.15),tr(t,5.0,5.75))*10)/10);FV.push(Math.round((1-tr(t,5.0,5.75))*100)/100)}
 var s={fl:90,dy:10,dx:-12,sc:1.35,face:"open",aL:{v:AL,d:7.2,lin:1},fL:{v:FL,d:7.2,lin:1},aR:{v:AR,d:7.2,lin:1},fR:{v:FR,d:7.2,lin:1},lL:{v:[-12,12,-12],d:.4,lin:1},lR:{v:[12,-12,12],d:.4,lin:1},hd:{v:HD,d:7.2,lin:1},ub:0};
 s.fv=ANK("o",FV,7.2,"80px 28px",1);
 s.hat='<path d="M67.5 26a12.5 12.5 0 0 1 25 0z" fill="'+c+'" stroke-width="1.8"/>';
 s.fg='<g stroke="none"><rect x="0" y="80" width="160" height="48" fill="'+c+'" opacity=".4"/></g><g style="'+AN("x",0,-20,1.6,0,"0px 0px",1)+'" fill="none" stroke="'+BDI+'" stroke-width="1.8" opacity=".6"><path d="M-20 80q10-6 20 0t20 0 20 0 20 0 20 0 20 0 20 0 20 0 20 0"/></g><g font-family="Comic Sans MS,Chalkboard SE,Segoe Print,cursive" font-size="8" fill="'+BDI+'" stroke="none" opacity=".75"><text x="6" y="14">front crawl</text><text x="6" y="24">breathe every 3rd stroke, alternating sides</text></g>';return s},
ell:function(c){var P=[],i,F=[],piv=[104,44],L=28,BP=[126,119],ba=[],bs=[],hnd=[],hl=[];
 for(i=0;i<8;i++){var p=i*45*Math.PI/180,fx=80+15*Math.cos(p),fy=117+4*Math.sin(p),gx=80+15*Math.cos(p+Math.PI),gy=117+4*Math.sin(p+Math.PI),r=leg(fx,fy,1,-.2),l=leg(gx,gy,1,-.2),tr=12*Math.cos(p),tl=-tr,ub=10,
  hR=[piv[0]-L*Math.sin(tr*Math.PI/180),piv[1]+L*Math.cos(tr*Math.PI/180)],hL=[piv[0]-L*Math.sin(tl*Math.PI/180),piv[1]+L*Math.cos(tl*Math.PI/180)],aR=arm(ub,hR[0],hR[1],.3,1),aL=arm(ub,hL[0],hL[1],.3,1);
  P.push({lR:r[0],sR:r[1],lL:l[0],sL:l[1],ub:ub,aR:aR[0],fR:aR[1],aL:aL[0],fL:aL[1],by:Math.abs(Math.sin(p))*-1.2});
  var b=function(x,y){var vx=x-BP[0],vy=y+3-BP[1];return[Math.round((Math.atan2(-vy,-vx)*180/Math.PI)*10)/10,Math.round(Math.sqrt(vx*vx+vy*vy)/50*100)/100]};
  ba.push(["rotate("+b(fx,fy)[0]+"deg) scaleX("+b(fx,fy)[1]+")","rotate("+b(gx,gy)[0]+"deg) scaleX("+b(gx,gy)[1]+")"]);hnd.push([tr,tl]);F.push([[fx-80,fy-117],[gx-80,gy-117]])}
 var s=PK(P,1.4,1),beam=function(k){return'<g transform="translate('+BP[0]+' '+BP[1]+')"><g style="'+ANK("rs",bdWrap(ba.map(function(x){return x[k]})),1.4,"0px 0px",1)+'"><line x1="0" y1="0" x2="-50" y2="0" stroke-width="3"/></g></g>'},pad=function(k){return'<g style="'+ANK("t",bdWrap(F.map(function(x){return x[k]})),1.4,"0px 0px",1)+'"><path d="M68 120h24" stroke="'+BDI+'" stroke-width="4"/></g>'},lev=function(k){return'<g style="'+ANK("r",bdWrap(hnd.map(function(x){return x[k]})),1.4,piv[0]+"px "+piv[1]+"px",1)+'"><line x1="'+piv[0]+'" y1="'+piv[1]+'" x2="'+piv[0]+'" y2="'+(piv[1]+L+3)+'" stroke-width="3"/></g>'};
 s.bg='<g stroke-width="2.2"><path d="M30 124H140" /><path d="M130 114L128 46M104 44L128 49"/><rect x="117" y="34" width="24" height="11" rx="2" fill="#fff"/></g><circle cx="128" cy="112" r="11" fill="'+c+'" fill-opacity=".45" stroke-width="2" style="'+AN("r",0,360,.6,0,"128px 112px",1)+'"/><path d="M128 101v22M117 112h22" stroke-width="1" style="'+AN("r",0,360,.6,0,"128px 112px",1)+'"/>'+beam(1)+beam(0)+pad(1)+pad(0)+lev(1)+lev(0);return s},
stairs:function(c){var A={aL:24,fL:-8,aR:-38,fR:-50,lL:-80,sL:88,lR:3,sR:0,ub:8,by:0},B={aL:6,fL:-10,aR:-14,fR:-30,lL:-34,sL:30,lR:14,sR:8,ub:8,by:-3};
 var s=PK([A,B,mir(A),mir(B)],1.3);s.face="open";s.bg='<g style="'+AN("t","0px,0px","-24px,24px",1.3,0,"0px 0px",1)+'" fill="#fff" stroke-width="2"><path d="M104 88h24v8h-24zM128 64h24v8h-24zM152 40h24v8h-24zM80 112h24v8H80zM56 136h24v8H56z"/></g>';return s},
box:function(c){var fa=[100,66],R=Math.PI/180,sh=function(bx,by,ub){return[80+bx+30*Math.sin(ub*R),by+80-30*Math.cos(ub*R)]},
 pose=function(q){var bx=q.bx,by=q.by,ub=q.ub,l=leg(fa[0]-bx,120-by,1,-.3),r=leg(fa[1]-bx,120-by-(q.ry||0),1,-.3),a=arm(ub,q.lh[0]-bx,q.lh[1]-by,.2,1),b=arm(ub,q.rh[0]-bx,q.rh[1]-by,0,1);return{bx:bx,by:by,ub:ub,lL:l[0],sL:l[1],lR:r[0],sR:r[1],aL:a[0],fL:a[1],aR:b[0],fR:b[1]}},
 mix=function(a,b,u){var m=function(x,y){return x+(y-x)*u};return{bx:m(a.bx,b.bx),by:m(a.by,b.by),ub:m(a.ub,b.ub),lh:[m(a.lh[0],b.lh[0]),m(a.lh[1],b.lh[1])],rh:[m(a.rh[0],b.rh[0]),m(a.rh[1],b.rh[1])],ry:m(a.ry||0,b.ry||0)}},
 /* straight punches: the fist travels in a straight line from the chin to full arm extension at shoulder height; the shoulder pushes forward (jab: lead-side step and lean; cross: rear hip and trunk rotate, rear heel lifts). The arm is straight at impact. */
 gl=[101,50],gr=[91,51],G0={bx:2,by:7,ub:5,lh:gl,rh:gr},G1={bx:2,by:9,ub:5,lh:gl,rh:gr},
 JL={bx:1,by:8,ub:3,lh:[99,51],rh:gr},JS=sh(5,7,8),J={bx:5,by:7,ub:8,lh:[JS[0]+30.4,JS[1]-5],rh:gr},
 CL={bx:0,by:8,ub:-4,lh:[100,51],rh:[87,52]},CS=sh(0,7,18),C={bx:0,by:7,ub:18,lh:[98,50],rh:[CS[0]+30.4,CS[1]-5],ry:3},
 Q=[[0,G0],[12.5,G1],[24.2,JL],[25.9,mix(JL,J,.33)],[27.5,mix(JL,J,.7)],[29.2,J],[30.8,J],[32.5,mix(J,G0,.45)],[34.8,mix(J,G0,.8)],[37.5,G0],[50,G1],[60.8,CL],[62.7,mix(CL,C,.33)],[64.7,mix(CL,C,.7)],[66.7,C],[68.3,C],[71,mix(C,G0,.4)],[74,mix(C,G0,.8)],[76.7,G0],[87.5,G1]],
 P=Q.map(function(q){return pose(q[1])}),pc=Q.map(function(q){return q[0]}).concat([100]),
 s=PK(P,2.4,1,pc),c1=29.2,c2=66.7,bagx=Math.round((JS[0]+30.4+8.5)*10)/10,bw=22,bc=bagx+bw/2,sw=function(c0,m){return[[c0,0,"linear"],[c0+3.5,-m*.33,"cubic-bezier(.2,.8,.4,1)"],[c0+9,-m],[c0+27,0]]};
 s.dy=0;s.hL=bdGlove(c);s.hR=bdGlove(c);s.face="fwd";
 s.bg='<g style="'+ANP("r",[[0,0]].concat(sw(c1,12),sw(c2,13),[[100,0]]),2.4,bc+"px 4px")+'"><line x1="'+bc+'" y1="4" x2="'+bc+'" y2="30"/><rect x="'+bagx+'" y="30" width="'+bw+'" height="56" rx="10" fill="'+c+'" fill-opacity=".6" stroke-width="2.2"/></g><path d="M0 -8l4 8 -8 -2 5 6 -5 6 8 -2 -4 8 -3 -7 -8 2 5 -6 -5 -6 8 2z" transform="translate('+(bagx+2)+' '+Math.round(JS[1]-5)+')" fill="#ffd27a" stroke="none" style="'+ANP("o",[[0,0],[c1-.5,0],[c1+.5,1],[c1+7,0],[c2-.5,0],[c2+.5,1],[c2+7,0],[100,0]],2.4,"0px 0px")+'"/>'+bdFloor(122)+'<text x="6" y="14" font-size="8" fill="'+BDI+'" stroke="none" opacity=".7" font-family="Comic Sans MS,Chalkboard SE,Segoe Print,cursive">orthodox stance · jab, then cross</text>';return s},
yoga:function(c){var PR=[arm(0,79,63,-1,.3),arm(0,81,63,1,.3)],M={aL:12,aR:-12},U={aL:140,aR:-140},F={ub:118,aL:242,aR:-118},T={aL:PR[0][0],fL:PR[0][1],aR:PR[1][0],fR:PR[1][1],lR:-76,sR:140,lL:2,hd:0},
 s=PK([M,U,F,U,T,T],11);s.face="calm";s.bg='<ellipse cx="80" cy="122" rx="52" ry="4.5" fill="'+c+'" fill-opacity=".5" stroke-width="1.5"/>'+bdSpark(30,50,0,c)+bdSpark(130,40,.6,c);return s},
clean:function(c){var s=bdTool(7,26,70,90,1.4,[{l:-8,r:10,sl:6,sr:0},{l:4,r:-10,sl:0,sr:8}],1);s.face="open";
 s.fg='<g style="'+ANK("x",sx([-7,7]),1.4,"0px 0px")+'"><line x1="95" y1="62" x2="108" y2="116" stroke="#9b7653" stroke-width="2.6"/><path d="M99 116h18l3 7h-24z" fill="'+c+'" stroke-width="1.8"/></g>';
 s.fg='<g transform="translate(10 0)">'+s.fg+'</g>';s.bg=bdFloor(123)+bdSpark(30,40,0,c)+bdSpark(128,56,.5,c)+bdSpark(40,92,.9,c);return s},
laundry:function(c){var ub=34,L=12,H=function(x,l){return arm(ub,x,78-l,0,1)},p=function(l){var a=H(104,l),b=H(116,l);return{ub:ub,aL:a[0],fL:a[1],aR:b[0],fR:b[1],lL:-4,lR:8}},
 /* both hands hold the shirt: it lifts off the table with the arms, pauses, and is set back down */
 pc=[0,30,45,75,100],P=[p(0),p(L),p(L),p(0)],s=PK(P,3.6,1,pc);s.face="open";
 s.bg='<g stroke-width="2.2"><path d="M86 84h66M92 84v36M146 84v36"/></g><g style="'+ANP("t",[[0,[0,0]],[30,[0,-L]],[45,[0,-L]],[75,[0,0]],[100,[0,0]]],3.6,"0px 0px",true)+'"><path d="M96 82l4-3h22l4 3-3 2H99z" fill="'+c+'" fill-opacity=".75" stroke-width="1.8"/></g>';return s},
yard:function(c){var s=bdTool(7,26,70,90,1.5,[{l:-8,r:10,sl:6,sr:0},{l:4,r:-10,sl:0,sr:8}],-1);s.face="open";
 s.fg='<g style="'+ANK("x",sx([7,-7]),1.5,"0px 0px")+'"><line x1="95" y1="62" x2="108" y2="116" stroke="#9b7653" stroke-width="2.6"/><path d="M100 116h20M102 116v7M108 116v7M114 116v7M120 116v7" stroke="'+BDI+'" stroke-width="1.8"/></g>';
 s.fg='<g transform="translate(10 0)">'+s.fg+'</g>';s.bg=bdFloor(123)+'<circle cx="30" cy="22" r="9" fill="#ffd27a" stroke="none" style="'+AN("s",.9,1.1,2,0,"30px 22px")+'"/><g fill="'+c+'" stroke="none"><path d="M120 30q5-8 10 0q-5 6-10 0" style="'+AN("t","0px,0px","-12px,70px",3,0,"0px 0px",1)+'"/><path d="M140 20q5-8 10 0q-5 6-10 0" style="'+AN("t","0px,0px","-16px,90px",3.8,1.4,"0px 0px",1)+'"/></g><ellipse cx="40" cy="120" rx="10" ry="3" fill="'+c+'" fill-opacity=".6" stroke="none"/>';return s},
drive:function(c){var C=[97,80],rx=4.5,ry=12,T=-14*Math.PI/180,pt=function(a){var x=rx*Math.cos(a),y=ry*Math.sin(a);return[C[0]+x*Math.cos(T)-y*Math.sin(T),C[1]+x*Math.sin(T)+y*Math.cos(T)]},
 D=[0,28,0,-28],P=D.map(function(d){var r=d*Math.PI/180,h1=pt(r),h2=pt(Math.PI+r),a1=arm(0,h1[0],h1[1]-30,0,1),a2=arm(0,h2[0],h2[1]-30,0,1);return{aL:a2[0],fL:a2[1],aR:a1[0],fR:a1[1],hd:d/9}}),s=PK(P,4.4),
 dots=bdWrap(D.map(function(d){var q=pt(-Math.PI/2+d*Math.PI/180);return[Math.round((q[0]-C[0])*10)/10,Math.round((q[1]-C[1])*10)/10]}));
 s.nolegs=1;s.dy=30;s.face="fwd";
 s.bg='<path d="M26 88L36 40H94L108 88z" fill="#eaf5fb" stroke-width="2.2"/><path d="M62 92V64q0-5 5-5" stroke-width="2.4"/><path d="M97 80L110 98" stroke-width="2.4"/><ellipse cx="97" cy="80" rx="4.5" ry="12" transform="rotate(-14 97 80)" fill="#fff" fill-opacity=".6" stroke-width="2.6"/><circle cx="97" cy="80" r="2" fill="'+BDI+'" stroke="none"/><circle cx="97" cy="80" r="1.8" fill="'+c+'" stroke-width="1" style="'+ANK("t",dots,4.4,"0px 0px")+'"/>'+bdGround(.4,c);
 var w=function(x){return'<circle cx="'+x+'" cy="109" r="15" fill="#fff" stroke-width="2.4"/><g style="'+AN("r",0,360,.45,0,x+"px 109px",1)+'"><path d="M'+x+' 98v22M'+(x-11)+' 109h22M'+(x-8)+' 101l16 16M'+(x+8)+' 101l-16 16" stroke-width="1.4"/></g><circle cx="'+x+'" cy="109" r="2.6" fill="'+c+'" stroke-width="1.4"/>'};
 s.fg='<path d="M14 118V96q0-8 10-8H108L146 92q8 2 8 10V118z" fill="'+c+'" stroke-width="2.4"/><path d="M104 90h8" stroke-width="2.4"/>'+w(40)+w(122);return s},
study:function(c){var ub=12,H=function(x,y){return arm(ub,x,y-20,0,1)},hl=H(86,86),R=[[95,86,12],[98,86,13],[95,86.4,12],[99,86,12],[96,86,3],[96,86,-3],[96,86,-3],[96,86,8],[94,86,12],[98,86,13],[95,86,12],[97,86,11]],
 P=R.map(function(r){var w=H(r[0],r[1]);return{ub:ub,aL:hl[0],fL:hl[1],aR:w[0],fR:w[1],hd:r[2],lL:-86,sL:88,lR:-90,sR:90}}),s=PK(P,15);
 s.dy=20;s.face="focus";s.hR='<line x1="80" y1="81" x2="76" y2="86" stroke="#e8a73c" stroke-width="2.2"/>';
 s.bg='<path d="M62 62q0-6 6-6M62 62V108M56 104H92M60 104V122M88 104V122" stroke-width="2.4"/><path d="M70 90H152M112 94V122M148 94V122" stroke-width="2.4"/><rect x="86" y="86" width="34" height="4" fill="#fff" stroke-width="1.4"/><path d="M92 87.5h22" stroke-width="1" opacity=".7" style="'+ANK("sx",[.05,1],15,"92px 87px",1)+'"/><rect x="124" y="80" width="22" height="10" rx="1.5" fill="'+c+'" fill-opacity=".5" stroke-width="1.5"/><circle cx="136" cy="48" r="16" fill="#ffd27a" fill-opacity=".45" stroke="none" style="'+AN("s",.85,1.1,3,0,"136px 48px")+'"/><path d="M134 80V62M134 62l-10-10" stroke-width="2"/>';
 s.nolegs=0;return s},
read:function(c){var ub=0,hl=arm(ub,67,70-20,-.6,1),H=[[92,71],[92,71],[94,70.5],[88,66],[80,63.5],[73,66],[66,70.5],[66,72],[80,73],[92,71]],HDs=[0,0,1,2,3,2,1,1,0,0],pc=[0,56,60,64,67,70,73,76,84,90,100],
 P=H.map(function(h,i){var a=arm(ub,h[0],h[1]-20,.6,1);return{aL:hl[0],fL:hl[1],aR:a[0],fR:a[1],hd:HDs[i]}}),s=PK(P,10,1,pc),pg=function(ty,sc,o){return"translateY("+ty+"px) scaleX("+sc+");opacity:"+o};
 s.nolegs=1;s.dy=20;s.face="calm";
 s.bg='<path d="M44 116V58q0-16 16-16h40q16 0 16 16v58z" fill="'+c+'" fill-opacity=".5" stroke-width="2.4"/><path d="M52 60q0-6 8-6h40q8 0 8 6" stroke-width="1.4" opacity=".6"/><path d="M48 102h64q6 0 6 6v8H42v-8q0-6 6-6z" fill="'+c+'" fill-opacity=".75" stroke-width="2.2"/><ellipse cx="136" cy="116" rx="12" ry="3" fill="'+c+'" fill-opacity=".4" stroke="none"/><path d="M130 116V76M130 76q-8 0-8 8" stroke-width="2"/><circle cx="130" cy="72" r="10" fill="#ffd27a" fill-opacity=".5" stroke="none" style="'+AN("s",.85,1.1,3,0,"130px 72px")+'"/>';
 s.fg='<path d="M66 70l14 4v14l-14-4z" fill="#fff" stroke-width="1.8"/><path d="M80 74l14-4v14l-14 4z" fill="#fff" stroke-width="1.8"/><g style="'+ANP("rs",[[0,pg(0,1,0)],[6,pg(0,1,1)],[60,pg(0,1,1)],[64,pg(-5,.5,1)],[67,pg(-7,0,1)],[70,pg(-5,-.5,1)],[73,pg(0,-1,1)],[92,pg(0,-1,1)],[100,pg(0,-1,0)]],10,"80px 80px",true)+'"><path d="M80 74l14-4v14l-14 4z" fill="#fff" stroke-width="1.8"/><path d="M84 77l7-2M84 81l7-2" stroke-width="1" opacity=".6"/></g><path d="M80 74v14" stroke-width="1.8"/><path d="M40 92q0-8 8-8h6v28h-14z M120 92q0-8-8-8h-6v28h14z" fill="'+c+'" fill-opacity=".85" stroke-width="2.2"/><path d="M75 101L65 112L67 124M67 124h-9M85 101L95 112L93 124M93 124h9" stroke-width="2.4"/><circle cx="92" cy="71" r="3.6" fill="#fff" stroke-width="1.8" style="'+ANP("t",[[0,[0,0]],[56,[0,0]],[60,[2,-.5]],[64,[-4,-5]],[67,[-12,-7.5]],[70,[-19,-5]],[73,[-26,-.5]],[76,[-26,1]],[84,[-12,2]],[90,[0,0]],[100,[0,0]]],10,"0px 0px",true)+'"/>';return s},
tasks:function(c){var ub=8,H=function(y){return arm(ub,108,y,0,1)},rest=arm(ub,100,86,.5,1),h=[H(54),H(54),H(64),H(64),H(74),H(74),rest],P=h.map(function(a,i){return{ub:ub,aR:a[0],fR:a[1],aL:12,fL:-10,hd:i%2?-3:2}}),
 ck=function(y,on){return'<path d="M104 '+y+'l4 4 8-9" stroke="#3fb67a" stroke-width="2.4" style="'+ANK("o",on,4.2,"0px 0px")+'"/>'},s=PK(P,4.2);
 s.face="";s.hR='<line x1="80" y1="81" x2="86" y2="76" stroke="#e8a73c" stroke-width="2.2"/>';
 s.bg='<rect x="96" y="38" width="46" height="52" rx="5" fill="#fff" stroke-width="2.2"/><rect x="111" y="33" width="16" height="9" rx="3" fill="'+c+'" fill-opacity=".6" stroke-width="1.8"/><path d="M120 56h16M120 66h16M120 76h16" stroke-width="1.4" opacity=".6"/><rect x="101" y="49" width="6" height="6" stroke-width="1.4"/><rect x="101" y="59" width="6" height="6" stroke-width="1.4"/><rect x="101" y="69" width="6" height="6" stroke-width="1.4"/>'+ck(53,sx([0,0,1,1,1,1,1]))+ck(63,sx([0,0,0,0,1,1,1]))+ck(73,sx([0,0,0,0,0,0,1]));return s},
med:function(c){var dy=28,a=arm(0,67,107-dy,-1,.3),b=arm(0,93,107-dy,1,.3),s={dy:dy,nolegs:1,br:[1,1.03,4],aL:a[0],fL:a[1],aR:b[0],fR:b[1],face:"calm",hd:{v:[0,2,0,-2,0],d:8}};
 /* easy pose (sukhasana), front view: thighs turn out to the sides, knees settle low; the shins cross in front of the pelvis at the midline and each foot tucks under the opposite knee */
 s.bg='<circle cx="80" cy="76" r="44" fill="none" stroke="'+c+'" stroke-width="2" style="'+AN("s",.7,1.25,4,0,"80px 76px")+'" opacity=".6"/><circle cx="80" cy="76" r="44" fill="none" stroke="'+c+'" stroke-width="2" style="'+AN("s",.7,1.25,4,2,"80px 76px")+'" opacity=".6"/><ellipse cx="80" cy="125" rx="40" ry="4" fill="'+c+'" fill-opacity=".45" stroke="none"/>'+
 '<path d="M77 108L58 114M83 108L102 114" stroke-width="2.8"/>'+
 '<path d="M102 114L74 124M74 124L68 122.5" stroke-width="2.8"/>'+
 '<path d="M58 114L86 124M86 124L92 122.5" stroke-width="2.8"/>';return s},
cook:function(c){var P=[],i,ub=6;for(i=0;i<8;i++){var p=i*45*Math.PI/180,a=arm(ub,104+3*Math.cos(p),66+2*Math.sin(p),0,1);P.push({ub:ub,aR:a[0],fR:a[1],aL:30,fL:-75,hd:Math.cos(p)*2})}
 /* stirring arm: the hand stays at least 22 units from the shoulder so the elbow never flexes past 90 degrees */
 var s=PK(P,1.6,1);s.face="open";s.hat='<path d="M68 18q-4-14 8-12q4-6 10 0q12-2 8 12z" fill="#fff" stroke-width="1.8"/><rect x="68" y="16" width="24" height="5" fill="#fff" stroke-width="1.8"/>';
 s.hR='<g transform="rotate(90 80 81)"><line x1="80" y1="81" x2="80" y2="111" stroke="#9b7653" stroke-width="2.6"/><ellipse cx="80" cy="113" rx="4" ry="3" fill="#9b7653" stroke="none"/></g>';
 s.fg='<rect x="0" y="100" width="160" height="28" fill="#fff" stroke-width="2.2"/><path d="M58 100v-16h56v16z" fill="'+c+'" fill-opacity=".6" stroke-width="2.2"/><path d="M54 88h-8M118 88h8" stroke-width="2.2"/><g fill="#fff" stroke="'+BDI+'" stroke-width="1.3" opacity=".9"><circle cx="72" cy="78" r="4" style="'+AN("t","0px,0px","0px,-22px",1.8,0)+'"/><circle cx="88" cy="80" r="3.4" style="'+AN("t","0px,0px","0px,-26px",2.2,.7)+'"/><circle cx="100" cy="78" r="4" style="'+AN("t","0px,0px","0px,-20px",1.6,1.1)+'"/></g>';return s},
sleep:function(c){return{fl:-90,dy:10,br:[1,1.03,3.2],aL:[10],aR:[-10],lL:[2],lR:[-2],face:"sleep",
 bg:'<rect x="6" y="100" width="148" height="8" rx="4" fill="#fff" stroke-width="2.4"/><path d="M10 100v22M150 100v22" stroke-width="2.4"/><ellipse cx="34" cy="96" rx="16" ry="6" fill="'+c+'" fill-opacity=".7" stroke-width="2"/><circle cx="130" cy="26" r="11" fill="#ffd27a" stroke="none"/><circle cx="135" cy="23" r="9" fill="#fffef9" stroke="none"/>',
 fg:'<g style="'+AN("s",1,1.04,3.2,0,"90px 100px")+'"><path d="M50 82q40-10 100 6v14h-100z" fill="'+c+'" fill-opacity=".7" stroke-width="2.4"/></g><g fill="'+BDI+'" stroke="none" font-family="Comic Sans MS,Chalkboard SE,Segoe Print,cursive"><text x="56" y="62" font-size="14" style="'+AN("t","0px,0px","10px,-20px",3,0)+'">z</text><text x="70" y="52" font-size="11" style="'+AN("t","0px,0px","10px,-18px",3,1.1)+'">z</text><text x="82" y="44" font-size="9" style="'+AN("t","0px,0px","8px,-14px",3,2)+'">z</text></g>'}}
};
function bdStyle(){var el=document.getElementById("bdstyle");if(!el){el=document.createElement("style");el.id="bdstyle";document.head.appendChild(el)}
 el.textContent="@keyframes bdblink{0%,92%,100%{transform:scaleY(1)}95%{transform:scaleY(.1)}}.buddy.paused *{animation-play-state:paused!important}.buddy.still *{animation-play-state:paused!important;animation-delay:0s!important}"+Object.keys(BDK).map(function(k){return BDK[k]}).join("")}
function animOn(){return S.an!==false}
function animToggle(){S.an=!animOn();save();var b=document.getElementById("buddy");if(b)b.classList.toggle("still",!animOn());var v=document.getElementById("bdan");if(v)v.textContent=animOn()?"🏃":"🧍";if(PAGE=="setup"||PAGE=="settings")draw()}
var BDFWD=["str","run","walk","cyc","row","ell","stairs","box","clean","yard","laundry"];
function buddyHtml(id){var f=BUD[id];if(!f)return"";var a=ART[id]||["#7ec8c8","#2a6f6f"],c=bdTint(a[0]);var sp=f(c);if(BDFWD.indexOf(id)>=0)sp.face="fwd";var svg='<svg viewBox="0 0 160 128" width="100%" height="140" role="img" aria-label="Animated cartoon doing '+esc(aOf(id)?aOf(id).n:id)+'" preserveAspectRatio="xMidYMid meet">'+bdFig(sp,c)+'</svg>';bdStyle();
 var bs="position:absolute;top:6px;width:auto;margin:0;padding:6px 10px;font-size:16px;background:#fff;color:#222;border:1px solid #ccc";
 return'<div id="buddy" class="card buddy'+(animOn()?"":" still")+'" style="padding:4px 0 0;overflow:hidden;position:relative;background:#fffef9;border:1px solid #e4e0d2">'+svg+'<button class="ib" aria-label="Voice guidance" id="bdvo" onclick="voiceToggle()" style="'+bs+';right:8px">'+(voiceOn()?"🗣":"🔇")+'</button><button class="ib" aria-label="Cartoon animation" id="bdan" onclick="animToggle()" style="'+bs+';right:52px">'+(animOn()?"🏃":"🧍")+'</button></div>'}
function setBuddyPause(){var b=document.getElementById("buddy");if(b)b.classList.toggle("paused",!!(run&&run.paused));var v=document.getElementById("bdvo");if(v)v.textContent=voiceOn()?"🗣":"🔇"}
function buddyInject(){if(typeof run=="undefined"||!run||run.fin||PAGE!="run"||!cur||!BUD[cur.id]||document.getElementById("buddy"))return;var a=document.getElementById("app");if(!a)return;var pb=a.querySelector(".pb")||a.querySelector(".nav");if(pb){pb.insertAdjacentHTML("afterend",buddyHtml(cur.id));setBuddyPause()}else if(a.querySelector(".voice")){var vn=a.querySelector(".voice .nav");(vn?vn:a.querySelector(".voice")).insertAdjacentHTML(vn?"afterend":"afterbegin",buddyHtml(cur.id));setBuddyPause()}}
try{new MutationObserver(buddyInject).observe(document.getElementById("app")||document.body,{childList:true,subtree:true})}catch(e){}
