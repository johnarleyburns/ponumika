/* Ponumika for Apple Watch (mockup), designed for the 41 mm screen (176 x 215 pt) and scaled for other sizes.
   Shares data with the iPhone prototype through localStorage "clad5" and reuses its engine, figures and data. */
(function(){
var q=function(s){return document.querySelector(s)},pad=function(n){return("0"+n).slice(-2)};
var W=S.watch=S.watch||{};["hap","snd","voice"].forEach(function(k){if(W[k]===undefined)W[k]=true});if(!W.size)W.size=41;
var st={stack:[{id:"face"}],skip:0,dim:false,spd:1,hrm:0};
var R=null,SC={},BAN=null,AC=null,FM=null,NA=null,RT=null,CM=null,DAYV=null,lastKey="",lastSig="",lastMin=-1;
var HP=[["Tap",[40]],["Double tap",[40,60,40]],["Triple tap",[30,50,30,50,30]],["Long buzz",[170]],["Rising",[20,30,40,30,70]],["Falling",[70,30,40,30,20]]],PENT=[523.25,587.33,659.25,783.99,880];
var ZC=["#7fd8ff","#30d158","#ffd60a","#ff9f0a","#ff453a"],HRF={str:.65,run:.76,cyc:.68,row:.72,swim:.7,ell:.7,stairs:.78,box:.78,dance:.7,walk:.52,yoga:.45,clean:.5,laundry:.45,yard:.55,cook:.42,drive:.4,study:.38,read:.36,tasks:.4,med:.34,sleep:.3},MET={str:5,run:9,cyc:7,row:7,swim:7,ell:6,stairs:8,box:8,dance:6,walk:3.5,yoga:3,clean:3.3,laundry:2.3,yard:4,cook:2.5,drive:1.5,study:1.3,read:1.3,tasks:1.5,med:1.2,sleep:1};
var SIZES={40:[162,197],41:[176,215],45:[198,242]};
function esc2(s){return String(s==null?"":s).replace(/[&<>"]/g,function(c){return{"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;"}[c]})}
function top(){return st.stack[st.stack.length-1]}
function go(id,p){st.stack.push({id:id,p:p||{}});render(true,1)}
function back(){if(st.stack.length>1)st.stack.pop();render(true,-1)}
function home(){st.stack=[{id:"face"}];render(true,-1)}
function app(pg){st.stack=[{id:"face"},{id:"app",p:{pg:pg||0}}];render(true,1)}
function actIdx(id){var i=A.findIndex(function(a){return a.id==id});return i<0?0:i}
function name(id){var a=aOf(id);return a?a.n:id}
function colors(id){return ART[id]||["#2a6f6f","#10303a"]}
function grad(id){var a=colors(id);return"linear-gradient(160deg,"+a[0]+","+a[1]+")"}
function dark(id){return typeof rcDark=="function"?rcDark(colors(id)[0]):"#0d2330"}
/* figures: still (tiles, hero) and animated (activity screens), both full size */
function sfig(id){return'<span class="sfg">'+tileFig(id)+'</span>'}
function recol(h){h=h.replace(/<text[\s\S]*?<\/text>/g,"");return h.replace(/r="12.5" fill="#fff"/g,'r="12.5" fill="rgba(12,28,38,.55)"').replace(/fill="#fff"/g,'fill="rgba(255,255,255,.4)"').replace(/fill="#eaf5fb"/g,'fill="rgba(255,255,255,.07)"')}
function afig(id){var f=BUD[id];if(!f)return"";var c=bdTint(colors(id)[0]),sp,h="",old=BDI,on=W.anim!==false;try{sp=f(c);if(typeof BDFWD!="undefined"&&BDFWD.indexOf(id)>=0)sp.face="fwd";BDI="#f4f9fa";BDNF=false;h=recol(bdFig(sp,c))}catch(e){h=""}BDI=old;try{bdStyle()}catch(e){}
 return'<span class="wfg buddy'+(on?"":" still")+(R&&R.paused?" paused":"")+'" role="img" aria-label="Animated cartoon doing '+esc2(name(id))+'"><svg viewBox="0 0 160 128" preserveAspectRatio="xMidYMid meet">'+h+'</svg></span>'}
/* ---------- haptics, tones, voice ---------- */
function haptic(id,label){var i=actIdx(id),p=HP[i%6];
 if(W.hap){var c=q("#wcase");c.classList.remove("buzz");void c.offsetWidth;c.classList.add("buzz");try{navigator.vibrate&&navigator.vibrate(p[1])}catch(e){}}
 q("#hap").textContent=(W.hap?"Haptic: "+p[0]:"Haptics off")+(W.snd?" · bell "+Math.round(PENT[i%5]*(i>=15?2:i>=10?1.5:i>=5?1.25:1))+" Hz":"")+(label?" · "+label:"");
 if(W.snd)tone(id)}
function tone(id){try{var i=actIdx(id),f=PENT[i%5]*(i>=15?2:i>=10?1.5:i>=5?1.25:1);AC=AC||new (window.AudioContext||window.webkitAudioContext)();var t=AC.currentTime;[1,2.76].forEach(function(m,k){var o=AC.createOscillator(),g=AC.createGain();o.type="sine";o.frequency.value=f*m;g.gain.setValueAtTime(.0001,t);g.gain.exponentialRampToValueAtTime(k?.05:.16,t+.01);g.gain.exponentialRampToValueAtTime(.0001,t+1.1);o.connect(g);g.connect(AC.destination);o.start(t);o.stop(t+1.2)})}catch(e){}}
function speak2(t){if(!W.voice)return;try{var u=new SpeechSynthesisUtterance(t);speechSynthesis.cancel();speechSynthesis.speak(u)}catch(e){}}
function banner(title,body,acts,ms){BAN&&clearTimeout(BAN);var b=q("#ban");b.innerHTML="<b>"+esc2(title)+"</b>"+esc2(body)+(acts?'<div class="bb">'+acts+"</div>":"");b.classList.add("on");if(ms!==0)BAN=setTimeout(function(){b.classList.remove("on")},ms||4500)}
function unban(){q("#ban").classList.remove("on")}
/* ---------- data helpers ---------- */
function weekMin(){var t=Date.now();return S.hist.filter(function(h){return h.d&&t-h.d<7*864e5&&REX.indexOf(hid(h))>=0}).reduce(function(a,h){return a+(h.min||0)},0)}
function dayMin(off){var d=new Date();d.setHours(0,0,0,0);var a=d.getTime()-off*864e5,b=a+864e5;return S.hist.filter(function(h){return h.d>=a&&h.d<b}).reduce(function(s,h){return s+(h.min||0)},0)}
function nextEv(){var n=new Date(),cur=n.getHours()*60+n.getMinutes();for(var d=0;d<8;d++){var dt=new Date(n.getTime()+d*864e5),s=iso(dt),o=calOcc(s);for(var i=0;i<o.length;i++){var p=o[i].time.split(":"),m=+p[0]*60+ +p[1];if(d>0||m+o[i].dur>cur){if(d==0&&calDone(o[i],s))continue;return{e:o[i],d:d,s:s}}}}return null}
function suggestion(){var r=recommend(),L=r.list;if(!L.length)return null;return{p:L[st.skip%Math.min(L.length,6)],ctx:r.ctx,n:Math.min(L.length,6)}}
function title(p){if(p.id=="rest")return"Take it easy today";var a=aOf(p.id);return p.ev?(p.ev.title||a.n):p.min+"-min "+(RNOUN[p.id]||a.n.toLowerCase())}
function defMin(id){var c=(S.cfg||{})[id];return c&&c.sel&&c.sel.min?c.sel.min:(S.last&&S.last.id==id&&S.last.min)||30}
function lenDefault(id){return id=="med"?10:id=="str"?30:defMin(id)}
function isOpenAct(id){var c=cuL().find(function(x){return x.id==id});return!!(c&&c.open)}
function lenTxt(e){return e.open?"Open-ended":e.dur+" min"}
function clock(){return(new Date()).toLocaleTimeString(undefined,{hour:"numeric",minute:"2-digit"}).replace(" ","")}
function ph(t){return'<div class="ph"><b>'+esc2(t)+'</b><span>'+clock()+'</span></div>'}
function dlabel(s){var t=iso(new Date()),y=iso(new Date(Date.now()+864e5));return s==t?"Today":s==y?"Tomorrow":isoDate(s).toLocaleDateString(undefined,{weekday:"short",month:"short",day:"numeric"})}
function repTxt(e){return e.rep=="once"?dlabel(e.date):e.rep=="daily"?"Every day":DORD.filter(function(x){return e.days.indexOf(x)>=0}).map(function(x){return DN[x].slice(0,2)}).join(" ")}
/* ---------- watch face ---------- */
var SCR={},PGS=[];
SCR.face=function(){var n=new Date(),sg=suggestion(),p=sg&&sg.p,pid=p&&p.id!="rest"?p.id:"sleep",live=R&&!R.fin;
 return'<div class="face"><div class="dt">'+n.toLocaleDateString(undefined,{weekday:"short"}).toUpperCase()+" "+n.getDate()+'</div><div class="tm">'+(n.getHours()%12||12)+":"+pad(n.getMinutes())+'</div>'+
 (live?'<button class="bt" data-a="resume" style="background:'+grad(R.id)+'"><span class="mf">'+sfig(R.id)+'</span><span><small>'+(R.paused?"Paused":"In progress")+'</small>'+esc2(name(R.id))+' · <span data-b="el">'+fmt(R.el)+'</span></span></button>':
 p?'<button class="bt" data-a="app" style="background:'+grad(pid)+'"><span class="mf">'+sfig(pid)+'</span><span><small>'+(p.ev?"On your calendar":"Suggested")+'</small>'+esc2(title(p))+'</span></button>':'<button class="bt" data-a="app" style="background:#1c1c1e">Open Ponumika</button>')+
 '<div class="fh" aria-hidden="true">‹ Calendar</div></div>'};
/* ---------- the app: swipe between pages, like Fitness ---------- */
SCR.app=function(p){var pg=p.pg||0;return PGS[pg][1]()};
PGS.push(["Today",function(){var sg=suggestion(),c=sg&&sg.ctx,h=ph("Today");
 if(sg){var p=sg.p,isR=p.id=="rest",pid=isR?"sleep":p.id,why=p.R&&p.R.length?p.R.join(". ")+".":"Matches your day.";
  h+='<div class="hero3" style="background:'+grad(pid)+'"><span class="hf">'+sfig(pid)+'</span><small>'+(p.ev?"On your calendar":"Suggested")+'</small><h2>'+esc2(title(p))+'</h2><button class="pill" data-a="'+(isR?"rest":"pick")+'" data-id="'+pid+'" data-min="'+(p.min||"")+'" data-ev="'+(p.ev?p.ev.id:"")+'" style="color:'+dark(pid)+'">'+(isR?"Log a rest day":"Start")+'</button></div><p class="t2" style="margin:0 4px 4px;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden">'+esc2(why)+'</p>'+(sg.n>1?'<button class="lnk" data-a="next">Something else</button>':'')}
 var td=c?c.today:[];h+='<p class="gh2">Today so far</p><div class="chips">'+(td.length?td.map(function(x){return'<span class="chip">'+esc2(name(hid(x)))+" · "+(x.min||1)+'m</span>'}).join(""):'<span class="chip">Nothing yet · your first one counts</span>')+'</div>';
 var ne=nextEv();if(ne)h+='<p class="gh2">Next up</p><button class="row" data-a="sched"><span class="dot" style="background:'+grad(ne.e.act)+'"></span><span class="rx">'+esc2(calName(ne.e))+'<small>'+dlabel(ne.s)+" · "+t12(ne.e.time)+'</small></span><span class="ch">›</span></button>';
 return h}]);
PGS.push(["Calendar",function(){var td=new Date(),h=ph("Calendar"),n0=new Date(),hm=pad(n0.getHours())+":"+pad(n0.getMinutes());
 for(var d=0;d<14;d++){var dt=new Date(td.getFullYear(),td.getMonth(),td.getDate()+d),s=iso(dt),occ=calOcc(s),done=d==0?S.hist.filter(function(x){return x.d&&iso(x.d)==s&&!x.rest}):[];
  if(d>0&&!occ.length)continue;
  h+='<div class="dh"><b>'+dlabel(s)+'</b><span>'+(d<2?dt.toLocaleDateString(undefined,{weekday:"short",day:"numeric"}):"")+'</span></div>';
  if(!occ.length&&!done.length)h+='<p class="t2" style="margin:0 4px 4px">Nothing scheduled.</p>';
  occ.forEach(function(e){var dn=calDone(e,s),late=d==0&&!dn&&e.time<hm;h+='<button class="row ev" data-hold="1" data-a="ev" data-id="'+e.id+'" data-s="'+s+'"><span class="et">'+t12(e.time).replace(" ","<br>")+'</span><span class="bar" style="background:'+colors(e.act)[0]+'"></span><span class="rx">'+esc2(calName(e))+'<small>'+lenTxt(e)+(dn?" · Done":late?" · Missed":"")+'</small></span><span class="acc">'+(dn?"✓":"")+'</span></button>'});
  done.forEach(function(x){h+='<div class="row" style="opacity:.8"><span class="dot" style="background:'+grad(hid(x))+'"></span><span class="rx">'+esc2(name(hid(x)))+'<small>'+(x.min||1)+' min · logged</small></span><span class="acc">✓</span></div>'})}
 return h+'<p class="t2" style="text-align:center;margin:8px 0 2px">Hold an item to edit or delete</p><div class="fbar"><button class="pill" data-a="newev" data-s="'+iso(td)+'">＋ New</button><button class="pill g" data-a="cal">Month</button></div>'}]);
PGS.push(["Activities",function(){var h=ph("Activities");CATS.forEach(function(g){h+='<p class="gh2">'+esc2(g[0])+'</p><div class="gg">'+g[1].map(function(id){return'<button class="tl" data-a="pick" data-id="'+id+'" style="background:'+grad(id)+'" aria-label="'+esc2(name(id))+'">'+sfig(id)+'<b>'+esc2(name(id))+'</b></button>'}).join("")+(g[0]=="Exercise"?'<button class="tl add" data-a="newact">＋ New</button>':"")+'</div>'});return h}]);
PGS.push(["Progress",function(){var w=weekMin(),pct=Math.min(1,w/150),days=[],mx=1;for(var i=6;i>=0;i--){var m=dayMin(i);days.push(m);mx=Math.max(mx,m)}var lab=["S","M","T","W","T","F","S"],nd=new Date();
 var bars='<div style="display:flex;align-items:flex-end;gap:5px;height:50px;margin:6px 4px 2px">'+days.map(function(m,i){var dd=new Date(nd.getTime()-(6-i)*864e5);return'<div style="flex:1;text-align:center"><div style="height:'+Math.max(3,m/mx*38)+'px;background:'+(i==6?"#35e4d4":"#1d6f63")+';border-radius:4px"></div><div class="t2" style="font-size:var(--w-cap)">'+lab[dd.getDay()]+'</div></div>'}).join("")+'</div>';
 var rec=S.hist.slice(-3).reverse().map(function(h){return'<div class="row"><span class="rx">'+esc2(name(hid(h)))+'<small>'+(h.min||1)+' min'+(h.d?" · "+new Date(h.d).toLocaleDateString(undefined,{weekday:"short"}):"")+'</small></span></div>'}).join("");
 return ph("Progress")+'<div class="ring" style="margin:0 auto;width:104px">'+ringSvg(pct,"#35e4d4",104)+'<div class="rc"><div class="big" style="font-size:var(--w-disp)">'+w+'</div><div class="t2">of 150 min</div></div></div><p class="t2" style="text-align:center;margin:2px 0">This week · WHO: 150 to 300 min</p>'+bars+(rec?'<p class="gh2">Recent</p>'+rec:'')}]);
PGS.push(["More",function(){var r=function(a,t,s){return'<button class="row" data-a="'+a+'"><span class="rx">'+t+(s?'<small>'+s+'</small>':'')+'</span><span class="ch">›</span></button>'};
 return ph("More")+r("newev","Schedule an activity")+r("newact","New activity")+r("mine","My activities",cuL().length+" yours")+r("logit","Log an activity","Already did one")+r("cal","Month calendar")+r("set","Settings")}]);
/* ---------- start screen ---------- */
SCR.start=function(p){var id=p.id,a=aOf(id),sp=id=="str",yg=id=="yoga",gk=Object.keys(typeof GOALS!="undefined"?GOALS:{}),auL={bell:"Haptics + bells",hap:"Haptics only",phone:"iPhone audio",none:"Silent"},top="",rest="";
 var hero='<div class="shero" style="background:'+grad(id)+'"><span class="sf">'+afig(id)+'</span><h2>'+esc2(a.n)+'</h2></div>',go='<button class="pill" data-a="go">Start</button>';
 if(sp){top='<button class="row" data-a="plan"><span class="rx">Routine<small>'+(p.items?p.items.length+" exercises · about "+estMin(p.items)+" min":"Loading…")+'</small></span><span class="ch">›</span></button>';
  rest='<p class="gh2">Goal</p><div style="display:flex;gap:4px;margin:0 0 4px">'+gk.map(function(k){return'<button class="pill sm '+(p.goal==k?"":"g")+'" data-a="goal" data-k="'+k+'" style="margin:0;padding:0 2px">'+esc2(GOALS[k].n)+'</button>'}).join("")+'</div>'}
 else if(yg){top='<button class="row" data-a="yr"><span class="rx">Routine<small>'+esc2(p.yn||"Choose")+'</small></span><span class="ch">›</span></button>'}
 else{top='<div class="seg2"><button class="'+(p.open?"":"on")+'" data-a="mode" data-v="t">Timed</button><button class="'+(p.open?"on":"")+'" data-a="mode" data-v="o">Open-ended</button></div>'+
  (p.open?'<p class="t2" style="text-align:center;margin:2px 0 6px">Counts up. Tips every 30 min.</p>':'<div class="lenrow"><button data-a="dm" data-d="-5" aria-label="Minus 5 minutes">−</button><div class="lm"><span class="big">'+p.min+'</span><span class="t2"> min</span></div><button data-a="dm" data-d="5" aria-label="Plus 5 minutes">＋</button></div>')}
 rest+='<button class="row" data-a="au"><span class="rx">Cues<small>'+auL[p.au]+'</small></span><span class="ch">›</span></button><label class="row" data-a="rem"><span class="rx">Use next time</span><span class="sw '+(p.rem?"on":"")+'" aria-hidden="true"></span></label>';
 return hero+top+go+rest};
SCR.au=function(){var o=[["bell","Haptics + bells"],["hap","Haptics only"],["phone","iPhone audio"],["none","Silent"]];return'<div class="ttl"><b>Cues</b></div>'+o.map(function(x){return'<button class="row" data-a="auset" data-v="'+x[0]+'"><span class="rx">'+x[1]+'</span><span class="acc">'+(SC.au==x[0]?"✓":"")+'</span></button>'}).join("")+'<p class="t2" style="margin:6px 4px">A different tap and bell for each activity.</p>'};
/* ---------- run ---------- */
function ringSvg(f,col,s,kind){var rr=s/2-5,C=2*Math.PI*rr;return'<svg width="'+s+'" height="'+s+'" viewBox="0 0 '+s+' '+s+'"><circle cx="'+s/2+'" cy="'+s/2+'" r="'+rr+'" fill="none" stroke="#222" stroke-width="6"/><circle '+(kind?'data-ring="'+kind+'" data-c="'+C+'" ':'')+'cx="'+s/2+'" cy="'+s/2+'" r="'+rr+'" fill="none" stroke="'+col+'" stroke-width="6" stroke-linecap="round" stroke-dasharray="'+(C*Math.max(0,Math.min(1,f)))+' '+C+'" transform="rotate(-90 '+s/2+' '+s/2+')"/></svg>'}
function zi(){var f=R.hr/(S.hr.max||190);return f<.6?0:f<.7?1:f<.8?2:f<.9?3:4}
function zbar(){var z=zi();return'<div class="zb">'+ZC.map(function(c,i){return'<i style="background:'+c+';opacity:'+(i==z?1:.22)+'"></i>'}).join("")+'</div>'}
SCR.run=function(){return R?RV[R.pages[R.page]](R):""};
/* ---------- pictures: optional strip on the run page, tap the name for the full view ---------- */
var PICSVG='<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="16" rx="3"/><circle cx="9" cy="10" r="1.6"/><path d="M4 18l5-5 4 4 3-3 4 4"/></svg>';
function nmb(n,sty){return'<button class="nmb" data-a="pic" aria-label="Show picture of '+esc2(n)+'" style="'+(sty||"")+'"><span>'+esc2(n)+'</span>'+PICSVG+'</button>'}
function frames(id,cls){var u='url(img/'+esc2(id)+'.jpg)';return'<span class="wfr '+(cls||"")+'"><i style="background-image:'+u+';background-position:0 0"></i><i style="background-image:'+u+';background-position:100% 0"></i></span>'}
function poseOf(r){var it=r.y&&r.y.items[r.y.i];return it?{id:it.p,n:it.n,has:!!(YA[it.p]&&YA[it.p].img)}:null}
function strip(r){if(!W.pic)return"";if(r.s){var it=r.items[r.s.i];return'<div class="wstrip" role="button" tabindex="0" data-a="pic" aria-label="Show larger">'+frames(it.id)+'</div>'}
 var p=poseOf(r);return p&&p.has?'<div class="wstrip pz" role="button" tabindex="0" data-a="pic" aria-label="Show larger"><img src="img/y/'+esc2(p.id)+'.jpg" alt="'+esc2(p.n)+'"></div>':""}
var RV={};
RV.metrics=function(r){var col=colors(r.id)[0],rem=r.open?"":Math.max(0,r.tot-r.el);
 return'<div class="mx" style="background:radial-gradient(120% 110% at 70% 60%,'+colors(r.id)[0]+' 0%,'+colors(r.id)[1]+' 100%)"><span class="mn">'+esc2(name(r.id))+'</span><span class="mp">'+(r.paused?"Paused":r.open?"Open-ended":"")+'</span>'+afig(r.id)+'</div>'+
 '<div class="big2" data-b="el">'+fmt(r.el)+'</div>'+
 (r.open?'<div class="t2" style="margin:1px 4px 0">elapsed · until you end it</div>':'<div class="pbar"><i data-bar style="width:'+Math.min(100,r.el/r.tot*100)+'%"></i></div><div class="t2" style="margin:2px 4px 0" data-b="rem">'+fmt(rem)+' left</div>')+
 '<div class="mrow"><span class="heart" aria-hidden="true">♥</span><span data-b="hr">'+Math.round(r.hr)+'</span><small>'+ZN[zi()][0]+'</small><span class="sp"></span><span data-b="kc">'+Math.round(r.kcal)+'</span><small>kcal</small></div>'+zbar()};
RV.tip=function(r){var h=r.heard[r.heard.length-1];return ph("Coach")+(h?'<div class="cuebox"><b style="color:#35e4d4;font-size:var(--w-cap)">'+esc2(h.k)+'</b><br>'+esc2(h.x)+'<small>'+(h.s?srcLine(h.s):'⚠ No source yet: general guidance')+'</small></div>':'<div class="cuebox">Tips arrive on the wrist at set moments, with a tap and a bell.<small>Each tip shows its source, or says so when it has none.</small></div>')+(r.heard.length>1?'<p class="gh2">Earlier</p>'+r.heard.slice(0,-1).reverse().slice(0,4).map(function(x){return'<div class="row" style="font-size:var(--w-cap)">'+esc2(x.x)+'</div>'}).join(""):"")};
RV.ctl=function(r){return'<div class="cg"><button class="cb r" data-a="end"><b>✕</b>End</button><button class="cb y" data-a="pause"><b>'+(r.paused?"▶":"❚❚")+'</b>'+(r.paused?"Resume":"Pause")+'</button>'+
 (r.open?'<button class="cb" data-a="tgv"><b>'+(W.voice?"🔊":"🔇")+'</b>Spoken tips</button>':'<button class="cb" data-a="more5"><b>+5</b>Add 5 min</button>')+'<button class="cb gr" data-a="hapt"><b>〰</b>Test my tap</button></div>'};
RV.np=function(r){return ph("Now playing")+'<div class="cuebox" style="text-align:center">Playing on iPhone<small>Audio follows your activity settings. Volume with the Digital Crown.</small></div><div class="stp" style="margin-top:8px"><button data-a="np" data-k="prev" aria-label="Previous">⏮</button><button data-a="np" data-k="play" aria-label="Play or pause">'+(r.play?"⏸":"▶")+'</button><button data-a="np" data-k="next" aria-label="Next">⏭</button></div><p class="t2" style="text-align:center;margin-top:8px">Volume '+Math.round(r.vol*100)+'%</p>'};
RV.set=function(r){var s=r.s,it=r.items[s.i],e=X(it.id),u=S.unit;
 if(s.ph=="rest")return'<div class="runtop"><span>Rest</span><span>'+esc2(e.n)+'</span></div><div class="ring" style="margin:2px auto;width:76px">'+ringSvg(s.left/s.restTot,"#ffd60a",76,"rest")+'<div class="rc"><div class="big" style="font-size:var(--w-title)" data-b="restl">'+fmt(s.left)+'</div></div></div><p class="t2 nx1">Next: '+esc2(s.nextTxt)+'</p><div class="fbar one"><button class="pill ck" data-a="skiprest" aria-label="Skip rest">✓</button></div>';
 if(s.ph=="hold")return'<div class="runtop"><span>Hold</span><span>Set '+(s.set+1)+' of '+it.sets+'</span></div><div style="font-weight:600;font-size:var(--w-body)">'+nmb(e.n)+'</div>'+strip(r)+'<div class="ring" style="margin:4px auto;width:'+(W.pic?76:104)+'px">'+ringSvg(s.left/s.holdTot,"#35e4d4",104,"hold")+'<div class="rc"><div class="big" style="font-size:var(--w-disp)" data-b="holdl">'+Math.ceil(s.left)+'</div><div class="t2">seconds</div></div></div><div class="fbar one"><button class="pill ck" data-a="skiphold" aria-label="Finish hold">✓</button></div>';
 return'<div class="runtop"><span>Set '+(s.set+1)+' of '+it.sets+'</span><span>'+(s.i+1)+'/'+r.items.length+'</span></div><div style="font-weight:600;font-size:var(--w-body);line-height:1.15;margin-bottom:6px">'+nmb(e.n)+'</div>'+strip(r)+'<div style="display:flex;gap:5px"><button class="fld '+(s.f=="w"?"on":"")+'" data-a="fld" data-k="w"><b>'+(s.w||"BW")+'</b><small>'+(s.w?u:"bodyweight")+'</small></button><button class="fld '+(s.f=="r"?"on":"")+'" data-a="fld" data-k="r"><b>'+s.r+'</b><small>reps</small></button></div>'+'<div class="fbar"><button class="pill g" data-a="adj" data-d="-1" aria-label="Decrease">−</button><button class="pill ck" data-a="doneset" aria-label="Done set">✓</button><button class="pill g" data-a="adj" data-d="1" aria-label="Increase">+</button></div>'};
RV.pose=function(r){var y=r.y,it=y.items[y.i],nx=y.items[y.i+1];return'<div class="runtop"><span>Pose '+(y.i+1)+' of '+y.items.length+'</span><span>'+(r.paused?"Paused":"")+'</span></div><div style="font-weight:600;font-size:var(--w-body);line-height:1.15">'+nmb(it.n)+'</div>'+strip(r)+'<div class="ring" style="margin:2px auto;width:'+(W.pic?52:60)+'px">'+ringSvg(y.left/it.h,"#35e4d4",W.pic?52:60,"pose")+'<div class="rc"><div class="big" style="font-size:var(--w-title)" data-b="posel">'+Math.ceil(y.left)+'</div></div></div>'+(W.pic?'':nx?'':'')+'<div class="fbar one"><button class="pill ck" data-a="skippose" aria-label="Next pose">✓</button></div>'};
function sig(){var r=R;return[r.page,r.paused,r.s?r.s.i+","+r.s.set+","+r.s.ph+","+r.s.f:"",r.y?r.y.i:"",r.heard.length,zi(),r.sets.length,Math.round(r.tot)].join("|")}
function updateRun(){var r=R;if(!r)return;var v={el:fmt(r.el),rem:r.open?"":fmt(Math.max(0,r.tot-r.el))+" left",hr:Math.round(r.hr),kc:Math.round(r.kcal)};
 document.querySelectorAll("#wv [data-b]").forEach(function(e){var k=e.dataset.b,x=v[k];if(k=="restl"&&r.s)x=fmt(r.s.left);else if(k=="holdl"&&r.s)x=Math.ceil(r.s.left);else if(k=="posel"&&r.y)x=Math.ceil(r.y.left);if(x!==undefined&&e.textContent!==String(x))e.textContent=x});
 var bar=q("#wv [data-bar]");if(bar&&r.tot)bar.style.width=Math.min(100,r.el/r.tot*100)+"%";
 document.querySelectorAll("#wv [data-ring]").forEach(function(c){var C=+c.dataset.c,f=c.dataset.ring=="rest"?r.s.left/r.s.restTot:c.dataset.ring=="hold"?r.s.left/r.s.holdTot:r.y.left/r.y.items[r.y.i].h;c.setAttribute("stroke-dasharray",(C*Math.max(0,Math.min(1,f)))+" "+C)})}
SCR.summary=function(p){var h=p.h;return'<div class="chk"><svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="#001a07" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12l5 5 9-10"/></svg></div><div class="ttl" style="justify-content:center"><b>'+esc2(h.n)+' done</b></div>'+
 '<div class="row"><span class="rx">Time<small>'+fmt(p.el)+'</small></span><span class="rx" style="flex:none;text-align:right">Active kcal<small>'+Math.round(p.kcal)+'</small></span></div>'+
 (h.hr?'<div class="row"><span class="rx">Avg heart rate<small>'+h.hr+' BPM</small></span></div><div class="zb">'+p.zt.map(function(s,i){return'<i style="flex:'+Math.max(.05,s)+';background:'+ZC[i]+'"></i>'}).join("")+'</div>':"")+
 (h.sets?'<div class="row"><span class="rx">Strength<small>'+h.sets+' sets'+(h.vol?' · '+h.vol+' '+S.unit+' total':'')+'</small></span></div>':'')+(p.tips?'<div class="row"><span class="rx">Tips heard<small>'+p.tips+'</small></span></div>':'')+
 '<p class="t2" style="text-align:center;margin:5px 0">Saved to Health and synced to iPhone</p><button class="pill" data-a="finish">Done</button>'};
SCR.confirm=function(){return'<div class="ttl"><b>End workout?</b></div><p class="t2" style="margin:0 4px 6px">'+fmt(R.el)+' so far.</p><button class="pill" data-a="save">Save</button><button class="pill r" data-a="discard">Discard</button><button class="pill g" data-a="back">Keep going</button>'};
SCR.pic=function(){var r=R;if(!r)return'<div class="ttl"><b>Picture</b></div>';
 if(r.s){var it=r.items[r.s.i],u='url(img/'+esc2(it.id)+'.jpg)';return'<button class="pic" data-a="back" aria-label="Close picture, '+esc2(X(it.id).n)+'"><span class="pf" data-l="Start" style="background-image:'+u+';background-position:0 0"></span><span class="pf" data-l="End" style="background-image:'+u+';background-position:100% 0"></span></button>'}
 var p=poseOf(r);return'<button class="pic" data-a="back" aria-label="Close picture, '+esc2(p.n)+'">'+(p.has?'<img src="img/y/'+esc2(p.id)+'.jpg" alt="'+esc2(p.n)+'"><small>'+esc2(p.n)+'</small>':'<small>No picture for this pose yet.</small>')+'</button>'};
SCR.set=function(){var sw=function(k,l,sub){return'<button class="row" data-a="tg" data-k="'+k+'"><span class="rx">'+l+(sub?'<small>'+sub+'</small>':'')+'</span><span class="sw '+(W[k]?"on":"")+'"></span></button>'};
 return'<div class="ttl"><b>Settings</b></div>'+sw("hap","Haptics","A different tap for each activity")+sw("snd","Bells","A different bell for each activity")+sw("voice","Spoken tips","Watch or AirPods")+sw("anim","Animated figures","Cartoon during activities")+sw("pic","Pictures","Exercise and pose on the run page")+
 '<div class="row"><span class="rx">Max heart rate</span><button class="pill g sm" data-a="hrm" data-d="-1" style="width:32px;margin:0">−</button><b>'+S.hr.max+'</b><button class="pill g sm" data-a="hrm" data-d="1" style="width:32px;margin:0">＋</button></div>'+
 '<div class="row"><span class="rx">Sync<small>iPhone through iCloud. No account, no telemetry.</small></span><span class="acc">✓</span></div>'};
/* ---------- render ---------- */
function render(reset,dir){var s=top(),wv=q("#wv"),sc=wv.scrollTop;if(!SCR[s.id])return;
 var key=s.id+(s.id=="run"&&R?R.page:"")+(s.id=="app"?s.p.pg:""),bk=s.id!="face"&&s.id!="run"&&s.id!="app"&&st.stack.length>1;
 var html=SCR[s.id](s.p||{});if(bk&&/<button class="pill( g| r)?"|class="fbar|data-a="back"|class="pic"/.test(html))bk=false;
 var html2=html,hs=html.indexOf('<div class="shero"')==0;wv.className="wv"+(s.id=="face"?" full":"")+(bk?(hs?" hasbk hs":" hasbk"):"")+(s.id=="run"?" run":"")+(dir?(dir>0?" sl":" sr"):"");
 wv.innerHTML=html+(bk?'<button class="bk" data-a="back" aria-label="Back">‹ Back</button>':"");wv.scrollTop=(!reset&&key==lastKey)?sc:0;lastKey=key;
 var d=q("#dots");d.innerHTML=s.id=="run"&&R?R.pages.map(function(_,i){return'<i class="'+(i==R.page?"on":"")+'"></i>'}).join(""):s.id=="app"?PGS.map(function(_,i){return'<i class="'+(i==(s.p.pg||0)?"on":"")+'"></i>'}).join(""):"";
 q("#scr").classList.toggle("dimmed",st.dim);if(R)lastSig=sig()}
/* ---------- actions ---------- */
var ACT={};
ACT.app=function(){app(0)};ACT.prog=function(){app(3)};ACT.sched=function(){app(1)};ACT.back=function(){back()};ACT.pic=function(){if(R&&!R.fin)go("pic")};ACT.set=function(){go("set")};
ACT.resume=function(){st.stack=[{id:"face"},{id:"run"}];render(true,1)};
ACT.next=function(){st.skip++;render()};
ACT.rest=function(){S.hist.push({n:"Rest day",id:"sleep",min:0,cues:0,d:Date.now(),rest:1});save();banner("Logged","Rest day. Enjoy it.");render()};
ACT.pick=function(d){if(R&&!R.fin)return banner("Busy","Finish "+name(R.id)+" first.");var id=d.id,ev=d.ev&&calL().find(function(x){return x.id==d.ev}),c=(S.cfg||{})[id],au=c&&c.sel&&c.sel.au=="music"?"phone":"bell",
 min=ev?ev.dur:d.min?+d.min:lenDefault(id),p={id:id,min:min,au:au,rem:!!c,ev:ev||null,goal:"hyp",open:ev?!!ev.open:!!((c&&c.sel&&c.sel.open)||isOpenAct(id))};
 if(id=="str"||id=="yoga")p.open=false;
 if(ev&&ev.cfg&&ev.cfg.sel&&ev.cfg.sel.au=="music")p.au="phone";
 if(id=="str"){p.goal=(ev&&ev.cfg&&ev.cfg.pg)||(c&&c.pg)||(typeof PL!="undefined"&&PL.goal)||"hyp";
  if(ev&&ev.cfg&&ev.cfg.pl){p.items=JSON.parse(JSON.stringify(ev.cfg.pl)).map(function(x){x.done=[];return x});SC.plan={items:p.items};p.src=ev.cfg.src}else buildPlan(p)}
 if(id=="yoga"){if(ev&&ev.cfg&&ev.cfg.yp){p.yitems=yExpand(ev.cfg.yp.map(function(x){return x.f?{f:x.f}:{p:x.p,h:x.h}}));p.yn=ev.cfg.rid?(YR(ev.cfg.rid)||{}).n:(ev.cfg.sum||"Scheduled routine")}else yDef(p)}
 if(!ready(id))return banner("Loading","Exercise data is still loading. Try again.");
 SC.au=p.au;go("start",p)};
function ready(id){return!(id=="str"||id=="yoga")||DATA=="ok"}
function buildPlan(p){if(DATA!="ok"){p.items=null;return}p.items=suggestPlan(p.goal,p.min||30);SC.plan={items:p.items}}
function yDef(p){if(DATA!="ok")return;var id=(S.last&&S.last.yr)||"sunrise-salute",r=YR(id)||YRT[0];if(r){p.yid=r.id;p.yn=r.n;p.yitems=yExpand(r.steps)}}
function yExpand(steps){var out=[];steps.forEach(function(s){if(s.p)out.push(yi(s.p,s.h));else if(s.f&&YFL[s.f])YFL[s.f].steps.forEach(function(q){var pid=q.p||q.id;if(YA[pid])out.push(yi(pid,q.h||YA[pid].hold||20))})});return out}
function yi(pid,h){var a=YA[pid]||{};return{p:pid,n:a.n||a.name||pid,h:Math.max(5,h||20)}}
function stepMin(t,dir){t.min=Math.max(1,Math.min(180,t.min+dir));render()}
ACT.dm=function(d){stepMin(top().p,+d.d)};ACT.mode=function(d){top().p.open=d.v=="o"};
ACT.goal=function(d){var t=top().p;t.goal=d.k;buildPlan(t)};
ACT.au=function(){go("au")};ACT.auset=function(d){var t=st.stack[st.stack.length-2].p;t.au=d.v;SC.au=d.v;back()};
ACT.rem=function(){var t=top().p;t.rem=!t.rem};ACT.go=function(){startRun(top().p)};
/* ---------- run engine ---------- */
function startRun(p){var id=p.id,cu=aOf(id);cur=cu;try{sel=initSel(id,{})}catch(e){}
 var r={id:id,p:p,el:0,paused:false,fin:false,hr:68,hrs:[],zt:[0,0,0,0,0],kcal:0,cues:[],ci:0,heard:[],sets:[],page:1,pages:["ctl","metrics","tip"],tot:p.min*60,open:!!p.open,au:p.au,play:true,vol:.5,t0:Date.now()};
 if(id=="str"){var items=SC.plan.items;if(!items||!items.length)return banner("No exercises","Pick a routine first.");items.forEach(function(it){it.done=[]});r.items=items;r.pages=["ctl","set","metrics"];r.tot=estMin(items)*60;var it0=items[0],l=S.ls[it0.id];r.s={i:0,set:0,ph:"work",f:"r",w:l?l[0]:0,r:l?l[1]:it0.reps[0],left:0,restTot:0}}
 else if(id=="yoga"){var y2=p.yitems;if(!y2||!y2.length)return banner("No poses","Pick a routine first.");r.y={items:y2,i:0,left:y2[0].h};r.pages=["ctl","pose","metrics"];r.tot=y2.reduce(function(a,x){return a+x.h},0)}
 else{var base=r.open?1800:r.tot,reps=r.open?24:1;for(var k=0;k<reps;k++)cu.cues.forEach(function(c,i){var x;try{x=exo(i,c[2])}catch(e){x=[c[2]]}var sk=false;try{sk=skp(c[1],i)}catch(e){}if(!sk)r.cues.push({t:c[0]*base+k*base,k:c[1],x:x[0],s:x[1]?undefined:SRC[(CITE[id]||[])[i]]})});r.cues.sort(function(a,b){return a.t-b.t})}
 if(r.open)r.tot=0;
 if(p.au=="phone")r.pages.push("np");
 R=r;st.stack=[{id:"face"},{id:"run"}];haptic(id,"Start");speak2("Starting "+cu.n);render(true,1)}
var lastT=Date.now();
function tick(){var now=Date.now(),dt=Math.min(1,(now-lastT)/1000)*st.spd;lastT=now;
 if(R&&!R.fin&&!R.paused){var r=R;r.el+=dt;
  var tgt=(HRF[r.id]||.45)*(S.hr.max||190)+(r.id=="str"&&r.s&&r.s.ph=="work"?8:0)-(r.id=="str"&&r.s&&r.s.ph=="rest"?10:0),ramp=Math.min(1,r.el/150);
  r.hr=st.hrm?st.hrm:r.hr+((68+(tgt-68)*ramp)-r.hr)*Math.min(1,.06*dt)+(Math.random()-.5)*(.8+dt*.01);r.hrs.push(r.hr);if(r.hrs.length>5000)r.hrs.shift();r.zt[zi()]+=dt;r.kcal+=(MET[r.id]||3)*3.5*70/200*dt/60;
  while(r.ci<r.cues.length&&r.cues[r.ci].t<=r.el){var c=r.cues[r.ci++];r.heard.push(c);haptic(r.id,c.k);banner(name(r.id),c.x,null,5000);speak2(c.x)}
  if(r.id=="str"&&r.s){var s=r.s;if(s.ph=="rest"){s.left-=dt;if(s.left<=0)endRest()}else if(s.ph=="hold"){s.left-=dt;if(s.left<=0)finishSet(true)}}
  if(r.id=="yoga"){r.y.left-=dt;if(r.y.left<=0)nextPose()}
  if(r.id!="str"&&r.id!="yoga"&&!r.open&&r.el>=r.tot){haptic(r.id,"Finished");complete()}}
 var s2=top().id;
 if(s2=="run"&&R&&!st.dim){if(sig()!==lastSig)render();else updateRun()}
 else if(s2=="face"){var mm=new Date().getMinutes();if(mm!==lastMin){lastMin=mm;render()}else updateRun()}}
function endRest(){var s=R.s;s.ph="work";var it=R.items[s.i],l=S.ls[it.id];if(s.set>=it.sets){s.i++;s.set=0;if(s.i>=R.items.length){complete();return}it=R.items[s.i];l=S.ls[it.id]}
 s.w=l?l[0]:0;s.r=l?l[1]:it.reps[0];if(it.u=="s"){s.ph="hold";s.holdTot=s.left=it.reps[0]}haptic("str","Next set");banner("Strength",X(it.id).n+" · set "+(s.set+1)+" of "+it.sets,null,3500);speak2(X(it.id).n)}
function finishSet(auto){var r=R,s=r.s,it=r.items[s.i];r.sets.push({id:it.id,n:it.done.length,w:s.w,r:auto?it.reps[0]:s.r,p:7,t:Math.round(r.el),u:it.u||"",hr:Math.round(r.hr)});it.done.push(1);if(!auto)S.ls[it.id]=[s.w,s.r,7];s.set++;
 var last=s.set>=it.sets&&s.i>=r.items.length-1;if(last){complete();return}
 s.nextTxt=s.set>=it.sets?X(r.items[s.i+1].id).n:X(it.id).n+" · set "+(s.set+1);s.restTot=s.left=it.rest||75;s.ph="rest";haptic("str","Rest");render()}
function nextPose(){var y=R.y;y.i++;if(y.i>=y.items.length){complete();return}y.left=y.items[y.i].h;haptic("yoga","Next pose");speak2(y.items[y.i].n)}
function complete(){var r=R;if(!r||r.fin)return;r.fin=true;var mins=Math.max(1,Math.round(r.el/60)),cu=aOf(r.id),hasHr=HRACT.indexOf(r.id)>=0,hrA=r.hrs.length?Math.round(r.hrs.reduce(function(a,b){return a+b},0)/r.hrs.length):0,
 h={n:cu.n,id:r.id,min:mins,cues:r.heard.length,d:Date.now(),au:"watch",st:r.t0,dev:"watch"};if(r.open)h.open=1;
 if(r.id=="str"){var vol=0,xb={},xo=[];r.sets.forEach(function(s){vol+=s.w*s.r;if(s.u=="s")return;if(!xb[s.id]){xb[s.id]=[];xo.push(s.id)}xb[s.id].push([s.w,s.r,s.p])});h.sets=r.sets.length;h.vol=Math.round(vol);h.ex=xo.map(function(i){return{id:i,s:xb[i]}});S.lp=r.items.filter(function(it){return it.done.length}).map(function(it){return{id:it.id,sets:it.done.length,reps:it.reps,rs:it.rs,u:it.u,rest:it.rest}})}
 if(hasHr){h.zt=r.zt.map(Math.round);h.hr=hrA}
 S.hist.push(h);S.hist=S.hist.slice(-200);if(r.p&&r.p.rem){S.cfg=S.cfg||{};S.cfg[r.id]={sel:{min:r.p.min,open:!!r.p.open,au:r.p.au=="phone"?"music":"ambient"},pg:r.p.goal}}else if(r.p&&r.p.rem===false&&S.cfg)delete S.cfg[r.id];
 save();haptic(r.id,"Complete");var zt=r.zt.slice();st.stack=[{id:"face"},{id:"summary",p:{h:h,el:r.el,kcal:r.kcal,zt:zt,tips:r.heard.length}}];render(true,1)}
ACT.finish=function(){R=null;home()};
ACT.pause=function(){if(!R)return;R.paused=!R.paused;haptic(R.id,R.paused?"Paused":"Resumed");render()};
ACT.more5=function(){R.tot+=300;banner("Added","5 more minutes.");render()};
ACT.hapt=function(){haptic(R.id,"Preview")};ACT.tgv=function(){W.voice=!W.voice;save();render()};
ACT.end=function(){go("confirm")};ACT.save=function(){st.stack.pop();complete()};ACT.discard=function(){R=null;home()};
ACT.fld=function(d){R.s.f=d.k};ACT.adj=function(d){var q2=R.s;if(q2.ph!="work")return;var k=+d.d;if(q2.f=="w"){var st2=S.unit=="kg"?2.5:5;q2.w=Math.max(0,q2.w+k*st2)}else q2.r=Math.max(1,q2.r+k);render()};ACT.doneset=function(){finishSet(false)};ACT.skiprest=function(){R.s.left=0;endRest()};ACT.r15=function(){R.s.left+=15;R.s.restTot+=15};ACT.skiphold=function(){finishSet(true)};ACT.skippose=function(){nextPose()};
ACT.np=function(d){var r=R;if(d.k=="play")r.play=!r.play;haptic(r.id,"Music "+d.k)};
ACT.tg=function(d){W[d.k]=W[d.k]===false?true:!W[d.k];save()};ACT.hrm=function(d){S.hr.max=Math.max(120,Math.min(220,S.hr.max+ +d.d));save()};
/* ---------- calendar: month, day, schedule, routines, new activity, log ---------- */
function cmInit(){if(!CM){var n=new Date();CM={y:n.getFullYear(),m:n.getMonth()}}}
SCR.cal=function(){cmInit();var y=CM.y,m=CM.m,first=new Date(y,m,1),lead=(first.getDay()+6)%7,dim=new Date(y,m+1,0).getDate(),td=iso(new Date()),cells="",i;
 for(i=0;i<lead;i++)cells+="<span></span>";
 for(i=1;i<=dim;i++){var s=y+"-"+pad(m+1)+"-"+pad(i),n=calOcc(s).length,dn=S.hist.some(function(h){return h.d&&iso(h.d)==s&&!h.rest});cells+='<button class="mc'+(s==td?" td":"")+'" data-a="day" data-s="'+s+'" aria-label="'+esc2(isoDate(s).toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric"}))+(n?", "+n+" scheduled":"")+'">'+i+'<i class="'+(n?"on":dn?"dn":"")+'"></i></button>'}
 return'<div class="mh"><b>'+first.toLocaleDateString(undefined,{month:"short",year:"numeric"})+'</b></div><div class="mw">'+DORD.map(function(x){return"<span>"+DN[x][0]+"</span>"}).join("")+'</div><div class="mg">'+cells+'</div><button class="pill sm" data-a="newev" data-s="'+td+'">＋ Schedule</button><div class="fbar fb3"><button class="pill g" data-a="mo" data-d="-1" aria-label="Previous month">‹</button><button class="pill g" data-a="back" aria-label="Back">Back</button><button class="pill g" data-a="mo" data-d="1" aria-label="Next month">›</button></div>'};
ACT.cal=function(){go("cal")};
ACT.mo=function(d){cmInit();CM.m+= +d.d;if(CM.m<0){CM.m=11;CM.y--}if(CM.m>11){CM.m=0;CM.y++}render()};
ACT.day=function(d){DAYV=d.s;st.stack=[{id:"face"},{id:"app",p:{pg:1}}];render(true,1)};
ACT.dd=function(d){DAYV=iso(new Date(isoDate(DAYV||iso(new Date())).getTime()+ +d.d*864e5+36e5));render()};
SCR.ev=function(p){var e=calL().find(function(x){return x.id==p.id});if(!e)return'<p class="t2">Removed.</p>';var s=p.s,t=s==iso(new Date());
 return'<div class="shero" style="background:'+grad(e.act)+'"><small>'+esc2(dlabel(s))+'</small><span class="sf">'+sfig(e.act)+'</span><h2>'+esc2(calName(e))+'</h2></div><p class="t2" style="margin:0 4px 6px;font-size:var(--w-cap);color:#c9c9ce">'+t12(e.time)+' · '+lenTxt(e)+' · '+repTxt(e)+(e.note?'<br>'+esc2(e.note):'')+(e.cfg&&e.cfg.sum?'<br>'+esc2(e.cfg.sum):'')+'</p>'+(t&&!calDone(e,s)?'<button class="pill" data-a="pick" data-id="'+e.act+'" data-ev="'+e.id+'">Start now</button>':'')+'<button class="pill g sm" data-a="editev" data-id="'+e.id+'" data-s="'+s+'">Edit</button>'+(e.rep!="once"?'<button class="pill g sm" data-a="skipday" data-id="'+e.id+'" data-s="'+s+'">Skip '+esc2(dlabel(s))+'</button>':'')};
ACT.ev=function(d){go("ev",{id:d.id,s:d.s})};
SCR.evmenu=function(p){var e=calL().find(function(x){return x.id==p.id});if(!e)return'<p class="t2">Removed.</p>';var t=p.s==iso(new Date());
 return'<div class="ttl"><b>'+esc2(calName(e))+'</b></div><p class="t2" style="margin:0 4px 6px">'+esc2(dlabel(p.s))+' · '+t12(e.time)+' · '+lenTxt(e)+'<br>'+repTxt(e)+'</p>'+(t&&!calDone(e,p.s)?'<button class="pill" data-a="pick" data-id="'+e.act+'" data-ev="'+e.id+'">Start now</button>':'')+
 '<button class="pill g" data-a="editev" data-id="'+e.id+'" data-s="'+p.s+'">Edit</button>'+(e.rep!="once"?'<button class="pill g" data-a="skipday" data-id="'+e.id+'" data-s="'+p.s+'">Skip '+esc2(dlabel(p.s))+'</button>':'')+
 '<button class="pill r" data-a="evdel" data-id="'+e.id+'">Delete'+(e.rep!="once"?" all":"")+'</button>'};
ACT.evdel=function(d){S.cal=calL().filter(function(x){return x.id!=d.id});save();banner("Deleted","Removed from your calendar.",null,2200);st.stack=[{id:"face"},{id:"app",p:{pg:1}}];render(true,-1)};
ACT.skipday=function(d){var e=calL().find(function(x){return x.id==d.id});if(e){(e.skip=e.skip||[]).push(d.s);save()}st.stack=[{id:"face"},{id:"app",p:{pg:1}}];render(true,-1)};
function blankEv(s,act){var d=isoDate(s||iso(new Date()));return{id:"",act:act||"yoga",title:"",time:"18:00",dur:act=="str"?45:60,open:isOpenAct(act),rep:"once",date:iso(d),days:[d.getDay()],note:"",cfg:null,skip:[]}}
ACT.newev=function(d){FM=blankEv(d.s);FM.isNew=true;go("form")};
ACT.editev=function(d){var e=calL().find(function(x){return x.id==d.id});FM=JSON.parse(JSON.stringify(e));FM.occ=d.s;go("form")};
function tparts(t){var h=+t.slice(0,2),m=+t.slice(3);return{h:h%12||12,m:m,pm:h>=12}}
SCR.form=function(){var f=FM,a=aOf(f.act),ai=f.act=="str"||f.act=="yoga";
 return'<div class="ttl"><b>'+(f.id?"Edit":"Schedule")+'</b></div>'+
 '<button class="row" data-a="fpick"><span class="dot" style="background:'+grad(f.act)+'"></span><span class="rx">Activity<small>'+esc2(a?a.n:"")+'</small></span><span class="ch">›</span></button>'+
 '<button class="row" data-a="ftime"><span class="rx">Starts<small>'+t12(f.time)+'</small></span><span class="ch">›</span></button>'+
 '<button class="row" data-a="flen"><span class="rx">Length<small>'+(f.open&&!ai?"Open-ended":f.dur+" min")+'</small></span><span class="ch">›</span></button>'+
 '<div style="display:flex;gap:4px;margin:2px 0 4px">'+[["once","Once"],["weekly","Weekly"],["daily","Daily"]].map(function(r){return'<button class="pill sm '+(f.rep==r[0]?"":"g")+'" data-a="frep" data-v="'+r[0]+'" style="margin:0;padding:0 2px">'+r[1]+'</button>'}).join("")+'</div>'+
 (f.rep=="weekly"?'<div class="dwk" role="group" aria-label="Days of the week">'+DORD.map(function(x){var on=f.days.indexOf(x)>=0;return'<button class="dwb'+(on?" on":"")+'" data-a="fday" data-x="'+x+'" role="checkbox" aria-checked="'+on+'" aria-label="'+FULLD[x]+'">'+DN[x][0]+'</button>'}).join("")+'</div>':'')+
 (f.rep=="once"?'<button class="row" data-a="fdate"><span class="rx">Date<small>'+dlabel(f.date)+'</small></span><span class="ch">›</span></button>':'')+
 (ai?'<button class="row" data-a="froute"><span class="rx">Routine<small>'+esc2(f.cfg&&f.cfg.sum?f.cfg.sum:"Suggested at start")+'</small></span><span class="ch">›</span></button>':'')+
 '<div class="row"><span class="rx" style="width:100%"><small>Note</small><input class="win" placeholder="Dictate or scribble" value="'+esc2(f.note)+'" maxlength="50" aria-label="Note"></span></div>'+
 '<button class="pill" data-a="fsave">Save</button>'+(f.id?(f.rep!="once"?'<button class="pill g sm" data-a="skipday" data-id="'+f.id+'" data-s="'+(f.occ||iso(new Date()))+'">Skip '+esc2(dlabel(f.occ||iso(new Date())))+' only</button>':'')+'<button class="pill r sm" data-a="fdel">Delete'+(f.rep!="once"?" all":"")+'</button>':'')};
ACT.frep=function(d){FM.rep=d.v;if(d.v=="weekly"&&!FM.days.length)FM.days=[isoDate(FM.date).getDay()]};
ACT.fday=function(d){var x=+d.x,i=FM.days.indexOf(x);if(i>=0)FM.days.splice(i,1);else FM.days.push(x)};
document.addEventListener("input",function(e){if(e.target.classList&&e.target.classList.contains("win")){var t=top().id;if(FM&&t=="form")FM.note=e.target.value;if(NA&&t=="newact")NA.n=e.target.value}});
ACT.fpick=function(){go("apick",{mode:"form"})};ACT.ftime=function(){go("tpick",{f:"h"})};ACT.flen=function(){go("lpick")};ACT.fdate=function(){go("dpick")};ACT.froute=function(){RT={tgt:"form"};go("route")};
ACT.fsave=function(){var f=FM;if(f.rep=="weekly"&&!f.days.length)return banner("Pick days","Choose at least one day.");
 var o={id:f.id||"e_"+Date.now().toString(36),act:f.act,title:(f.title||"").trim(),time:f.time,dur:f.dur,open:(f.open&&f.act!="str"&&f.act!="yoga")||undefined,rep:f.rep,date:f.date,days:f.days.slice(),note:(f.note||"").trim(),cfg:f.cfg||undefined,skip:f.skip||[],from:f.from||(f.rep=="once"?f.date:iso(new Date()))};
 if(cuL().some(function(c){return c.id==f.act}))S.cal=calL().filter(function(x){return x.act!=f.act||x.id==f.id});
 var l=calL(),i=l.findIndex(function(x){return x.id==o.id});if(i>=0)l[i]=o;else l.push(o);save();banner("Scheduled",name(o.act)+" · "+t12(o.time)+" · "+repTxt(o),null,2500);var s=o.rep=="once"?o.date:iso(new Date());FM=null;DAYV=s;st.stack=[{id:"face"},{id:"app",p:{pg:1}}];render(true,-1)};
ACT.fdel=function(){S.cal=calL().filter(function(x){return x.id!=FM.id});save();FM=null;st.stack=[{id:"face"},{id:"app",p:{pg:1}}];render(true,-1)};
SCR.apick=function(p){var h='<div class="ttl"><b>Activity</b></div>';CATS.forEach(function(g){h+='<p class="gh2">'+esc2(g[0])+'</p>'+g[1].map(function(id){var on=(p.mode=="form"&&FM&&FM.act==id);return'<button class="row" data-a="aset" data-id="'+id+'"><span class="dot" style="background:'+grad(id)+'"></span><span class="rx">'+esc2(name(id))+'</span><span class="acc">'+(on?"✓":"")+'</span></button>'}).join("")});return h+'<button class="pill g sm" data-a="newact">＋ New activity</button>'};
ACT.aset=function(d){var m=top().p.mode;if(m=="form"){FM.act=d.id;FM.cfg=null;var c=cuL().find(function(x){return x.id==d.id});if(FM.isNew||!FM.id){FM.dur=c?c.min:d.id=="yoga"?60:d.id=="str"?45:FM.dur;FM.open=!!(c&&c.open)}back()}else if(m=="log"){go("log",{id:d.id})}};
SCR.tpick=function(){var t=tparts(FM.time),f=top().p.f;return'<div class="ttl"><b>Starts at</b></div><div style="display:flex;gap:4px;margin:6px 0"><button class="fld '+(f=="h"?"on":"")+'" data-a="tf" data-k="h"><b>'+t.h+'</b><small>hour</small></button><button class="fld '+(f=="m"?"on":"")+'" data-a="tf" data-k="m"><b>'+pad(t.m)+'</b><small>min</small></button><button class="fld '+(f=="p"?"on":"")+'" data-a="tf" data-k="p"><b>'+(t.pm?"PM":"AM")+'</b><small>&nbsp;</small></button></div><p class="t2" style="text-align:center">Turn the Digital Crown</p><div class="stp" style="margin:8px 0"><button data-a="tstep" data-d="-1" aria-label="Decrease">−</button><button data-a="tstep" data-d="1" aria-label="Increase">＋</button></div><button class="pill" data-a="back">Done</button>'};
ACT.tf=function(d){top().p.f=d.k};
function tstep(d){var t=tparts(FM.time),f=top().p.f,h24=+FM.time.slice(0,2),m=t.m;if(f=="h")h24=(h24+d+24)%24;else if(f=="m")m=(m+d*5+60)%60;else h24=(h24+12)%24;FM.time=pad(h24)+":"+pad(m)}
ACT.tstep=function(d){tstep(+d.d)};
SCR.lpick=function(){var ai=FM.act=="str"||FM.act=="yoga";return'<div class="ttl"><b>Length</b></div>'+(ai?"":'<div class="seg2"><button class="'+(FM.open?"":"on")+'" data-a="fmode" data-v="t">Timed</button><button class="'+(FM.open?"on":"")+'" data-a="fmode" data-v="o">Open-ended</button></div>')+(FM.open&&!ai?'<p class="t2" style="text-align:center;margin:8px 0;font-size:var(--w-cap)">Counts up until you end it. The calendar block uses '+FM.dur+' min.</p>':'')+'<div style="text-align:center;margin:8px 0"><div class="big">'+FM.dur+'<span style="font-size:var(--w-body);color:#9a9aa0"> min</span></div><div class="stp" style="margin-top:8px"><button data-a="lstep" data-d="-5">−5</button><button data-a="lstep" data-d="-1">−</button><button data-a="lstep" data-d="1">＋</button><button data-a="lstep" data-d="5">+5</button></div></div><button class="pill" data-a="back">Done</button>'};
ACT.fmode=function(d){FM.open=d.v=="o"};ACT.lstep=function(d){FM.dur=Math.max(1,Math.min(600,FM.dur+ +d.d))};
SCR.dpick=function(){return'<div class="ttl"><b>Date</b></div><div style="text-align:center;margin:8px 0"><div class="big" style="font-size:var(--w-title)">'+dlabel(FM.date)+'</div><div class="t2" style="margin-top:4px">'+isoDate(FM.date).toLocaleDateString(undefined,{weekday:"long",year:"numeric"})+'</div><div class="stp" style="margin-top:10px"><button data-a="dstep" data-d="-7">−7</button><button data-a="dstep" data-d="-1">−</button><button data-a="dstep" data-d="1">＋</button><button data-a="dstep" data-d="7">+7</button></div></div><button class="pill" data-a="back">Done</button>'};
ACT.dstep=function(d){FM.date=iso(new Date(isoDate(FM.date).getTime()+ +d.d*864e5+36e5))};
SCR.route=function(){var tg=RT.tgt,y=(tg=="form"?FM.act:top0().id)=="yoga";if(DATA!="ok")return'<p class="t2">Loading routines…</p>';var L=lbS(),h='<div class="ttl"><b>Routine</b></div>';
 if(y){var mine=L.yr||[];h+=(mine.length?'<p class="gh2">My routines</p>'+mine.map(function(r,i){return'<button class="row" data-a="rset" data-t="m" data-i="'+i+'"><span class="rx">'+esc2(r.n)+'<small>'+r.items.length+' poses</small></span></button>'}).join(""):"")+'<p class="gh2">Built in</p>'+YRT.map(function(r){return'<button class="row" data-a="rset" data-t="b" data-id="'+r.id+'"><span class="rx">'+esc2(r.n)+'</span></button>'}).join("")}
 else{var mine2=L.xr||[];h+='<button class="row" data-a="rset" data-t="s"><span class="rx">Suggested for me<small>From your goal and length</small></span></button>'+(mine2.length?'<p class="gh2">My routines</p>'+mine2.map(function(r,i){return'<button class="row" data-a="rset" data-t="m" data-i="'+i+'"><span class="rx">'+esc2(r.n)+'<small>'+r.items.length+' exercises</small></span></button>'}).join(""):"")+'<p class="gh2">Programs</p>'+PROG.map(function(p,i){return p.sessions.map(function(s,j){return'<button class="row" data-a="rset" data-t="p" data-i="'+i+'" data-j="'+j+'"><span class="rx">'+esc2(p.n+(p.sessions.length>1?" · "+s.n:""))+'<small>'+esc2(p.lv)+'</small></span></button>'}).join("")}).join("")}
 return h};
function top0(){for(var i=st.stack.length-1;i>=0;i--)if(st.stack[i].id=="start")return st.stack[i].p;return{}}
function mkItems(d){var L=lbS();if(d.t=="m"){var r=L.xr[+d.i];return{items:r.items.filter(function(x){return X(x.id)}).map(function(x){var e=X(x.id);return{id:x.id,sets:x.sets,reps:[x.r0,x.r1],rest:e.mc=="compound"?120:75,u:e.cat=="stretching"?"s":undefined,done:[]}}),src:"My routine · "+r.n,n:r.n}}
 if(d.t=="p"){var p=PROG[+d.i],s=p.sessions[+d.j];return{items:s.items.filter(function(x){return X(x.id)}).map(function(x){var e=X(x.id);return{id:x.id,sets:x.sets,reps:x.reps?x.reps.slice():[x.rs[0],x.rs[0]],rs:x.rs?x.rs.slice():undefined,rest:e.mc=="compound"?120:75,u:e.cat=="stretching"?"s":undefined,done:[]}}),src:"Program: "+p.n+(p.sessions.length>1?" · "+s.n:""),n:p.n}}
 var g=(RT.tgt=="form"?"hyp":top0().goal)||"hyp";return{items:suggestPlan(g,RT.tgt=="form"?FM.dur:top0().min||30),src:"Suggested",n:"Suggested"}}
ACT.rset=function(d){var y=(RT.tgt=="form"?FM.act:top0().id)=="yoga";
 if(y){var items,nm,rid=null;if(d.t=="m"){var r=lbS().yr[+d.i];items=r.items.map(function(x){return yi(x.p,x.h)});nm=r.n}else{var r2=YR(d.id);items=yExpand(r2.steps);nm=r2.n;rid=r2.id}
  if(RT.tgt=="form")FM.cfg={sel:{min:FM.dur},yp:items.map(function(x){return{p:x.p,f:null,h:x.h,sd:"none",r:1,c:"",s:nm}}),rid:rid,sum:nm};else{var t=top0();t.yitems=items;t.yn=nm;t.yid=rid}}
 else{var m=mkItems(d);if(RT.tgt=="form")FM.cfg=d.t=="s"?null:{sel:{min:FM.dur},pl:m.items,src:m.src,sum:m.n};else{var t2=top0();t2.items=m.items;SC.plan={items:m.items};t2.src=m.src}}
 back()};
SCR.plan=function(){var t=top0(),P=t.items||[];return'<div class="ttl"><b>Routine</b><span>'+P.length+' exercises</span></div>'+(t.src?'<p class="t2" style="margin:0 4px 5px">'+esc2(t.src)+'</p>':'')+P.map(function(it){var e=X(it.id);return'<div class="row"><span class="rx">'+esc2(e?e.n:it.id)+'<small>'+rxTxt(it)+'</small></span></div>'}).join("")+'<button class="pill g sm" data-a="chroute">Choose a routine</button><button class="pill sm" data-a="back">Done</button>'};
ACT.chroute=function(){RT={tgt:"start"};go("route")};ACT.plan=function(){RT={tgt:"start"};go("route")};ACT.yr=function(){RT={tgt:"start"};go("route")};
ACT.newact=function(){NA={id:"",n:"",cat:0,base:"yoga",min:45,open:false,sch:false};go("newact")};
SCR.newact=function(){var n=NA;return'<div class="ttl"><b>'+(n.id?"Edit activity":"New activity")+'</b></div><div class="row"><span class="rx" style="width:100%"><small>Name</small><input class="win" placeholder="Judo, Tai chi…" value="'+esc2(n.n)+'" maxlength="40" aria-label="Activity name"></span></div>'+
 '<button class="row" data-a="ncat"><span class="rx">Category<small>'+CATN4[n.cat].replace("On the go and rest","Rest")+'</small></span><span class="ch">›</span></button>'+
 '<button class="row" data-a="nbase"><span class="dot" style="background:'+grad(n.base)+'"></span><span class="rx">Looks like<small>'+esc2(name(n.base))+'</small></span><span class="ch">›</span></button>'+
 '<button class="row" data-a="nlen"><span class="rx">Usual length<small>'+(n.open?"Open-ended":n.min+" min")+'</small></span><span class="ch">›</span></button>'+
 (n.id?'':'<label class="row" data-a="nsch"><span class="rx">Schedule it next<small>Time and days</small></span><span class="sw '+(n.sch?"on":"")+'" aria-hidden="true"></span></label>')+
 '<button class="pill" data-a="nsave">Save</button>'+(n.id?'<button class="pill r sm" data-a="ndel">Delete activity</button>':'')};
ACT.ncat=function(){go("ncat")};ACT.nbase=function(){go("nbase")};ACT.nlen=function(){go("nlen")};ACT.nsch=function(){NA.sch=!NA.sch};
SCR.ncat=function(){return'<div class="ttl"><b>Category</b></div>'+CATN4.map(function(c,i){return'<button class="row" data-a="ncset" data-i="'+i+'"><span class="rx">'+c.replace("On the go and rest","Rest")+'</span><span class="acc">'+(NA.cat==i?"✓":"")+'</span></button>'}).join("")};
ACT.ncset=function(d){NA.cat=+d.i;back()};
SCR.nbase=function(){return'<div class="ttl"><b>Looks like</b></div>'+CUB.map(function(id){return'<button class="row" data-a="nbset" data-id="'+id+'"><span class="dot" style="background:'+grad(id)+'"></span><span class="rx">'+esc2(name(id))+'</span><span class="acc">'+(NA.base==id?"✓":"")+'</span></button>'}).join("")};
ACT.nbset=function(d){NA.base=d.id;back()};
SCR.nlen=function(){return'<div class="ttl"><b>Usual length</b></div><div class="seg2"><button class="'+(NA.open?"":"on")+'" data-a="nmode" data-v="t">Timed</button><button class="'+(NA.open?"on":"")+'" data-a="nmode" data-v="o">Open-ended</button></div>'+(NA.open?'<p class="t2" style="text-align:center;margin:8px 0;font-size:var(--w-cap)">Counts up until you end it.</p>':'<div style="text-align:center;margin:8px 0"><div class="big">'+NA.min+'<span style="font-size:var(--w-body);color:#9a9aa0"> min</span></div><div class="stp" style="margin-top:8px"><button data-a="nstep" data-d="-5">−5</button><button data-a="nstep" data-d="-1">−</button><button data-a="nstep" data-d="1">＋</button><button data-a="nstep" data-d="5">+5</button></div></div>')+'<button class="pill" data-a="back">Done</button>'};
ACT.nmode=function(d){NA.open=d.v=="o"};ACT.nstep=function(d){NA.min=Math.max(1,Math.min(600,NA.min+ +d.d))};
ACT.nsave=function(){var i=q("#wv .win");if(i)NA.n=i.value;var n=(NA.n||"").trim();if(!n)return banner("Name needed","Dictate or type a name.");NA.n=n;var l=cuL(),c;
 if(NA.id){c=l.find(function(x){return x.id==NA.id});cuUnreg(NA.id);Object.assign(c,{n:n,cat:NA.cat,base:NA.base,min:NA.min,open:NA.open||undefined})}else{c={id:"c_"+Date.now().toString(36),n:n,cat:NA.cat,base:NA.base,min:NA.min,open:NA.open||undefined};l.push(c)}
 cuReg(c);save();var sch=NA.sch&&!NA.id;NA=null;
 if(sch){FM=blankEv(iso(new Date()),c.id);FM.dur=c.min;FM.open=!!c.open;FM.isNew=true;st.stack=[{id:"face"},{id:"app",p:{pg:1}},{id:"form"}];render(true,1)}else{banner("Saved",c.n,null,2200);st.stack=[{id:"face"},{id:"app",p:{pg:2}}];render(true,-1)}};
ACT.ndel=function(){var id=NA.id;cuUnreg(id);S.custom=cuL().filter(function(x){return x.id!=id});S.cal=calL().filter(function(e){return e.act!=id});save();NA=null;st.stack=[{id:"face"},{id:"app",p:{pg:2}}];render(true,-1)};
SCR.mine=function(){var l=cuL();return'<div class="ttl"><b>My activities</b></div>'+(l.length?l.map(function(c){var e=calL().find(function(x){return x.act==c.id});return'<button class="row" data-a="nedit" data-id="'+c.id+'"><span class="dot" style="background:'+grad(c.id)+'"></span><span class="rx">'+esc2(c.n)+'<small>'+(c.open?"Open-ended":c.min+" min")+' · '+(e?repTxt(e)+" "+t12(e.time):"Unscheduled")+'</small></span><span class="ch">›</span></button>'}).join(""):'<p class="t2" style="margin:0 4px 6px">None yet. Add judo, tai chi, a painting class…</p>')+'<button class="pill" data-a="newact">＋ New activity</button>'};
ACT.mine=function(){go("mine")};ACT.nedit=function(d){var c=cuL().find(function(x){return x.id==d.id});NA=JSON.parse(JSON.stringify(c));NA.sch=false;go("newact")};
ACT.logit=function(){go("apick",{mode:"log"})};
SCR.log=function(p){var m=top().p.min||(top().p.min=30);return'<div class="shero" style="background:'+grad(p.id)+';height:70px"><small>Log</small><span class="sf">'+sfig(p.id)+'</span><h2>'+esc2(name(p.id))+'</h2></div><div style="text-align:center;margin:6px 0"><div class="big">'+m+'<span style="font-size:var(--w-body);color:#9a9aa0"> min</span></div><div class="stp" style="margin-top:8px"><button data-a="lgs" data-d="-5">−5</button><button data-a="lgs" data-d="-1">−</button><button data-a="lgs" data-d="1">＋</button><button data-a="lgs" data-d="5">+5</button></div></div><button class="pill" data-a="lgsave">Log it, just finished</button>'};
ACT.lgs=function(d){var p=top().p;p.min=Math.max(1,(p.min||30)+ +d.d)};
ACT.lgsave=function(){var p=top().p,h={n:name(p.id),id:p.id,min:p.min||30,cues:0,d:Date.now(),au:"manual",dev:"watch"};S.hist.push(h);S.hist=S.hist.slice(-200);save();banner("Logged",h.n+" · "+h.min+" min",null,2500);DAYV=iso(new Date());st.stack=[{id:"face"},{id:"app",p:{pg:1}}];render(true,-1)};
/* reminders ten minutes before a scheduled item */
var REM={};function remCheck(){if(R&&!R.fin)return;var n=new Date(),s=iso(n),cur=n.getHours()*60+n.getMinutes();calOcc(s).forEach(function(e){var p=e.time.split(":"),m=+p[0]*60+ +p[1],k=e.id+s;if(REM[k]||calDone(e,s))return;if(m-cur<=10&&m-cur>=-2){REM[k]=1;st.dim=false;haptic(e.act,"Reminder");banner("Ponumika",calName(e)+" at "+t12(e.time),'<button class="pill sm" style="margin:0" data-n="go">Start</button><button class="pill g sm" style="margin:0" data-n="later">Later</button>',0);var b=q("#ban");b.dataset.id=e.act;b.dataset.ev=e.id;b.dataset.min=""}})}
setInterval(remCheck,20000);
/* ---------- input ---------- */
var LP=null,lpDone=false;
function lpStop(){if(LP){clearTimeout(LP.t);LP=null}}
q("#scr").addEventListener("pointerdown",function(e){lpDone=false;var r=e.target.closest("[data-hold]");if(!r||st.dim)return;LP={ox:e.clientX,oy:e.clientY,t:setTimeout(function(){LP=null;lpDone=true;var c=q("#wcase");if(W.hap){c.classList.remove("buzz");void c.offsetWidth;c.classList.add("buzz");try{navigator.vibrate&&navigator.vibrate(40)}catch(x){}}go("evmenu",{id:r.dataset.id,s:r.dataset.s})},550)}});
q("#scr").addEventListener("pointermove",function(e){if(LP&&Math.hypot(e.clientX-LP.ox,e.clientY-LP.oy)>10)lpStop()});
q("#scr").addEventListener("pointerup",function(){lpStop();if(lpDone)setTimeout(function(){lpDone=false},350)});q("#scr").addEventListener("pointercancel",lpStop);
q("#scr").addEventListener("click",function(ev){if(lpDone){lpDone=false;ev.preventDefault();return}if(st.dim){wake();return}var b=ev.target.closest("[data-a]");if(!b)return;ev.preventDefault();var a=b.dataset.a;if(ACT[a])ACT[a](b.dataset);if(!(R&&!R.fin&&top().id=="run"&&["pause","fld","doneset","skiprest","r15","skiphold","skippose","np","tgv","hapt","more5"].indexOf(a)<0&&false))render()});
var SCR_NOTIME={str:1,yoga:1};
function crown(d){if(st.dim){wake();return}var s=top();
 if(s.id=="tpick"){tstep(d>0?1:-1);render();return}if(s.id=="lpick"){FM.dur=Math.max(1,Math.min(600,FM.dur+(d>0?5:-5)));render();return}if(s.id=="dpick"){ACT.dstep({d:d>0?1:-1});render();return}
 if(s.id=="nlen"){NA.min=Math.max(1,Math.min(600,NA.min+(d>0?5:-5)));render();return}if(s.id=="log"){s.p.min=Math.max(1,(s.p.min||30)+(d>0?1:-1));render();return}
 if(s.id=="cal"){ACT.mo({d:d>0?1:-1});return}
 if(s.id=="start"&&!SCR_NOTIME[s.p.id]&&!s.p.open){stepMin(s.p,d>0?1:-1);return}
 if(s.id=="run"&&R){var pg=R.pages[R.page];if(pg=="set"&&R.s.ph=="work"){var sq=R.s;if(sq.f=="w"){sq.w=Math.max(0,Math.round((sq.w+(d>0?.5:-.5))*2)/2)}else sq.r=Math.max(1,sq.r+(d>0?1:-1));render();return}if(pg=="np"){R.vol=Math.max(0,Math.min(1,R.vol+(d>0?.05:-.05)));render();return}}
 q("#wv").scrollTop+=d*28}
function wake(){st.dim=false;render()}
q("#wcase").addEventListener("wheel",function(e){e.preventDefault();crown(e.deltaY>0?1:-1)},{passive:false});
var cr=q("#crown"),cy=null;cr.addEventListener("pointerdown",function(e){cy=e.clientY;cr.setPointerCapture(e.pointerId);cr.dataset.moved=""});
cr.addEventListener("pointermove",function(e){if(cy==null)return;var d=e.clientY-cy;if(Math.abs(d)>8){crown(d>0?1:-1);cy=e.clientY;cr.dataset.moved="1"}});
cr.addEventListener("pointerup",function(){cy=null;if(!cr.dataset.moved)press()});
function press(){if(st.dim){wake();return}var s=top();if(s.id=="pic"){back();return}if(s.id=="face")app(0);else home()}
function sideBtn(){if(st.dim){wake();return}if(R&&!R.fin){ACT.pause();return}if(top().id=="face")app(0);else back()}
q("#side").addEventListener("click",sideBtn);
function page(dir){var s=top();
 if(s.id=="run"&&R){var n=Math.max(0,Math.min(R.pages.length-1,R.page+dir));if(n!=R.page){R.page=n;render(true,dir)}return}
 if(s.id=="app"){var pg=(s.p.pg||0)+dir;if(pg<0){home();return}if(pg>=PGS.length)return;s.p.pg=pg;render(true,dir);return}
 if(s.id=="face"&&dir>0){app(1);return}
 if(dir<0&&s.id!="face")back()}
var px=0,py=0,pt=0;q("#scr").addEventListener("pointerdown",function(e){px=e.clientX;py=e.clientY;pt=Date.now()});
q("#scr").addEventListener("pointerup",function(e){var m=getComputedStyle(q("#dev")).transform.match(/matrix\(([^,]+)/),sc=m?+m[1]:1,dx=(e.clientX-px)/sc,dy=(e.clientY-py)/sc;
 if(Math.abs(dx)>34&&Math.abs(dy)<34&&Date.now()-pt<800){page(dx<0?1:-1)}});
q("#ctl").addEventListener("click",function(e){var b=e.target.closest("[data-c]");if(!b)return;var c=b.dataset.c;
 if(c=="up")crown(-1);else if(c=="down")crown(1);else if(c=="press")press();else if(c=="side")sideBtn();
 else if(c=="wrist"){st.dim=!st.dim;b.textContent=st.dim?"Raise wrist":"Lower wrist";render()}else if(c=="remind")remind();else if(c=="prev")page(-1);else if(c=="next")page(1)});
q("#spd").addEventListener("change",function(){st.spd=+this.value});
q("#hrm").addEventListener("input",function(){st.hrm=+this.value;q("#hrv").textContent=st.hrm?st.hrm+" bpm":"auto"});
q("#wsz").addEventListener("change",function(){W.size=+this.value;save();applySize()});
function remind(){var ne=nextEv(),id,txt,evid="",min="";if(ne&&ne.d==0){id=ne.e.act;txt=calName(ne.e)+" at "+t12(ne.e.time);evid=ne.e.id}else{var sg=suggestion();if(!sg)return;id=sg.p.id=="rest"?"sleep":sg.p.id;txt=title(sg.p);min=sg.p.min}
 st.dim=false;q("#scr").classList.remove("dimmed");q("#ctl [data-c=wrist]").textContent="Lower wrist";haptic(id,"Reminder");banner("Ponumika",txt,'<button class="pill sm" style="margin:0" data-n="go">Start</button><button class="pill g sm" style="margin:0" data-n="later">Later</button>',0);
 var b=q("#ban");b.dataset.id=id;b.dataset.ev=evid;b.dataset.min=min}
q("#ban").addEventListener("click",function(e){var b=e.target.closest("[data-n]");if(!b)return;var d=q("#ban").dataset;unban();if(b.dataset.n=="go"){if(R&&!R.fin){banner("Busy","Finish "+name(R.id)+" first.");return}st.stack=[{id:"face"}];ACT.pick({id:d.id,ev:d.ev,min:d.min})}});
window.addEventListener("storage",function(e){if(e.key!="clad5"||!e.newValue)return;try{var n=JSON.parse(e.newValue);for(var k in n)if(k!="watch")S[k]=n[k];(S.custom||[]).forEach(function(c){if(typeof cuReg=="function")cuReg(c)});if(!R)render()}catch(x){}});
/* ---------- sizes ---------- */
function applySize(){var z=SIZES[W.size]||SIZES[41],d=q("#dev");d.style.setProperty("--sw",z[0]+"px");d.style.setProperty("--sh",z[1]+"px");d.style.setProperty("--z",z[0]/176);q("#wsz").value=String(W.size);fit()}
function fit(){var s0=q("#stage"),d=q("#dev"),w=s0.clientWidth-12,h=s0.clientHeight-12,dw=d.offsetWidth,dh=d.offsetHeight,s=Math.max(.5,Math.min(w/dw,h/dh,2.4));d.style.transform="scale("+s+")"}
window.addEventListener("resize",fit);
try{bdStyle()}catch(e){}
applySize();setTimeout(fit,100);render(true);setInterval(tick,250);
var ld=setInterval(function(){if(DATA!="loading"){clearInterval(ld);if(top().id=="face"||top().id=="app")render()}},300);
window.__w={get FM(){return FM},get NA(){return NA},get DAYV(){return DAYV},st:st,get R(){return R},ACT:ACT,go:go,app:app,render:render,crown:crown,page:page};
})();
