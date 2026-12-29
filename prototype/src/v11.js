/* ===== v11: Today hero. A local, explainable recommendation engine (see RECOMMENDATION_ENGINE.md).
   Signals: time of day, weather (WeatherKit on iPhone; preview setting here), user history and habits, weekly goal progress, recovery.
   Everything is computed on this device. No account, no upload. ===== */
var RC={skip:0};
var RPR={ /* time-of-day priors: [startHour,endHour,weight] */
 str:[[6,9,.5],[16,20,.8]],run:[[6,9,.8],[16,19,.6]],walk:[[7,10,.5],[11,14,.5],[16,19,.6]],cyc:[[7,10,.4],[15,18,.5]],row:[[6,9,.3],[17,20,.3]],swim:[[6,9,.3],[17,20,.3]],ell:[[6,9,.3],[17,20,.3]],stairs:[[12,14,.3]],box:[[17,20,.5]],dance:[[18,21,.5]],
 yoga:[[6,9,.7],[19,22,.8]],med:[[5,9,.7],[12,14,.2],[20,23,.7]],clean:[[9,13,.4]],laundry:[[9,13,.3]],yard:[[9,12,.4],[15,18,.3]],cook:[[7,9,.3],[11,13,.4],[16,19,.7]],
 study:[[8,12,.6],[13,17,.5]],read:[[19,23,.7],[12,14,.2]],tasks:[[8,12,.6],[13,17,.5]],drive:[],sleep:[[21,24,.9],[0,5,.9]]};
var ROUT={run:1,walk:1,cyc:1,yard:1},RIND={str:1,yoga:1,ell:1,stairs:1,box:1,dance:1,row:1,swim:1},RHARD={run:1,box:1,row:1,swim:1,cyc:1,stairs:1},REX=["str","run","walk","cyc","row","swim","ell","stairs","box","dance","yoga"],RWD={study:1,tasks:1},RWE={clean:1,laundry:1,yard:1,cyc:1};
function rcGoals(){if(!S.goals)S.goals={week:150,focus:[]};return S.goals}
function rcDay(t){var d=new Date(t);return d.getFullYear()+"-"+(d.getMonth()+1)+"-"+d.getDate()}
function rcWx(){var w=S.wx;if(!w||w=="auto")return null;return{cold:{t:30,c:"dry",w:6},rain:{t:52,c:"rain",w:10},hot:{t:96,c:"clear",w:5},mild:{t:64,c:"clear",w:6}}[w]||null}
function rcTemp(t){return S.unit=="kg"?Math.round((t-32)*5/9)+"°C":Math.round(t)+"°F"}
function rcCtx(now){var d=new Date(now),h=d.getHours()+d.getMinutes()/60,dow=d.getDay(),H=S.hist.filter(function(x){return x.d&&now-x.d<60*864e5}),tk=rcDay(now),yk=rcDay(now-864e5);
 var ctx={now:now,h:h,dow:dow,we:dow==0||dow==6,wx:rcWx(),goals:rcGoals(),H:H,today:H.filter(function(x){return rcDay(x.d)==tk}),yest:H.filter(function(x){return rcDay(x.d)==yk})};
 var ws=new Date(now);ws.setHours(0,0,0,0);ws.setDate(ws.getDate()-((dow+6)%7));ctx.weekStart=ws.getTime();ctx.dayIdx=(dow+6)%7;
 ctx.weekMin=H.filter(function(x){return x.d>=ws.getTime()&&REX.indexOf(hid(x))>=0}).reduce(function(a,x){return a+(x.min||0)},0);
 ctx.last2=H.filter(function(x){return now-x.d<2*864e5}).reduce(function(a,x){return a+(x.min||0)},0);
 ctx.rested=!!(S.rest&&S.rest[tk]);return ctx}
function rcScore(id,c){var s=0,R=[],add=function(v,txt){if(!v)return;s+=v;if(v>0&&txt)R.push([v,txt])},h=c.h,pri=(RPR[id]||[]).reduce(function(a,w){return a+(h>=w[0]&&h<w[1]?w[2]:0)},0);
 var tod=h<11?"morning":h<17?"afternoon":h<21?"evening":"night";
 add(pri,{str:"Evenings are a good time to lift",yoga:h<12?"A gentle way to start the day":"A calm way to end the day",med:h<12?"A quiet start to the day":"A quiet way to wind down",sleep:"Time to wind down",read:"A good evening wind-down",cook:"Around mealtime",study:"A good focus window",tasks:"A good focus window"}[id]||("A good "+tod+" activity"));
 if(c.we&&RWE[id])add(.4,"Weekend is a good time for it");if(!c.we&&RWD[id])add(.3,"On a weekday focus block");
 /* habit: how often you did it within 2 hours of now */
 var hb=c.H.filter(function(x){return hid(x)==id&&Math.abs(new Date(x.d).getHours()-h)<=2}).length;add(Math.min(1.2,hb*.35),"You often do this around now");
 /* weather */
 var w=c.wx;if(w){var bad=w.c=="rain"||w.c=="snow"||w.t<32||w.t>92||w.w>25;
  if(ROUT[id]){if(w.c=="rain"||w.c=="snow")add(-1.4);else if(w.t<28)add(-.9);else if(w.t<40)add(-.3);else if(w.t>92)add(-1);else if(w.w>25)add(-.4);else if(w.t>=50&&w.t<=78)add(.7,"Pleasant out: "+rcTemp(w.t)+" and "+(w.c=="clear"?"clear":"dry"))}
  if(RIND[id]&&bad)add(.5,w.c=="rain"?"Rainy out, so indoors":w.t>92?"Hot out, so indoors":"Cold out, so indoors")}
 /* goal progress */
 var g=c.goals,exp=g.week*(c.dayIdx+(c.h>=12?.5:0))/7,def=exp-c.weekMin;
 if(REX.indexOf(id)>=0&&def>20&&!c.rested&&c.H.length>=3)add(Math.min(.9,def/80),"You are "+Math.round(def)+" min behind your weekly goal");
 if(REX.indexOf(id)>=0&&c.weekMin>=g.week)add(-.5);
 if(g.focus.indexOf(id)>=0)add(.5,"One of your focus activities");
 /* recovery and variety */
 var lastOf=function(i){var m=0;c.H.forEach(function(x){if(hid(x)==i&&x.d>m)m=x.d});return m},lt=lastOf(id),hrs=lt?(c.now-lt)/36e5:999;
 if(id=="str"){if(hrs<36)add(-1.6);else if(hrs>=40&&hrs<120)add(.5,"About "+Math.round(hrs/24)+" days since your last strength session");else if(hrs>=120)add(.3,"It has been a while since strength")}
 else if(RHARD[id]&&hrs<20)add(-.7);
 if(c.today.some(function(x){return hid(x)==id}))add(-1.2);
 if(c.yest.some(function(x){return hid(x)==id})&&id!="med"&&id!="read")add(-.2);
 /* after a hard day, favor gentle options */
 var hardY=c.yest.some(function(x){return hid(x)=="str"||RHARD[hid(x)]});if(hardY&&(id=="walk"||id=="yoga"||id=="med"))add(.6,"Light after yesterday's "+(c.yest.some(function(x){return hid(x)=="str"})?"strength session":"hard workout"));
 if(id=="drive")s=-9;if(id=="sleep"&&(h<21&&h>5))s=-9;
 return{id:id,s:s,R:R.sort(function(a,b){return b[0]-a[0]}).slice(0,2).map(function(r){return r[1]})}}
function rcDur(id,c){var m=c.H.filter(function(x){return hid(x)==id&&x.min}).slice(-5).map(function(x){return x.min}).sort(function(a,b){return a-b});if(m.length)return Math.max(5,Math.min(90,m[Math.floor(m.length/2)]));return{str:40,run:20,walk:20,cyc:30,row:20,swim:25,ell:25,stairs:15,box:20,yoga:15,med:10,clean:30,laundry:30,yard:30,cook:30,study:45,read:30,tasks:45,sleep:15}[id]||20}
function recommend(now){var c=rcCtx(now||Date.now()),L=A.map(function(a){return rcScore(a.id,c)}).sort(function(a,b){return b.s-a.s}).filter(function(x){return x.s>-5});
 /* rest candidate when the last two days were heavy or this is the third heavy day in a row */
 var rest=c.last2>=150&&!c.rested&&!c.today.length;
 if(rest)L.unshift({id:"rest",s:99,R:["You have been active for "+Math.round(c.last2)+" min over two days"]});
 L.forEach(function(x){if(x.id!="rest")x.min=rcDur(x.id,c)});return{ctx:c,list:L}}
function rcCtxLine(c){var p=[];if(c.wx)p.push((c.wx.c=="rain"?"Rainy":c.wx.t<40?"Cold and dry":c.wx.t>90?"Hot":"Mild and dry")+" out, "+rcTemp(c.wx.t)+".");
 if(c.yest.some(function(x){return hid(x)=="str"}))p.push("You lifted yesterday, so today can be lighter.");else if(c.yest.length)p.push("You were active yesterday.");else if(!c.H.length)p.push("Here is a good place to start.");else p.push("Nothing logged yesterday, so a fresh start.");return p.join(" ")}
function rcGreet(h){return h<5?"Still up?":h<12?"Good morning.":h<17?"Good afternoon.":h<21?"Good evening.":"Good night."}
function rcFig(id){return tileFig(id)}
var RNOUN={str:"strength session",run:"easy run",walk:"walk",cyc:"ride",row:"row",swim:"swim",ell:"elliptical",stairs:"stair climb",box:"boxing session",dance:"dance session",yoga:"yoga flow",med:"meditation",clean:"clean-up",laundry:"laundry",yard:"yard work",cook:"cooking",study:"study block",read:"reading",tasks:"task block",sleep:"wind-down"};
function rcDark(h){var m=/^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(h);if(!m)return"#0d2330";return"#"+[1,2,3].map(function(i){return("0"+Math.round(parseInt(m[i],16)*.42).toString(16)).slice(-2)}).join("")}
function sugHtml(){if(busy())return"";var r=recommend(),c=r.ctx,L=r.list;if(!L.length)return"";var i=RC.skip%Math.min(L.length,6),p=L[i],isR=p.id=="rest",a=isR?{n:"Take it easy today",e:"",id:"sleep"}:aOf(p.id),g=ART[a.id]||["#2a6f6f","#10303a"],d=new Date(c.now),
 date=d.toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric"}),why=p.R.length?p.R.join(". ")+".":"Matches your day.",ex=!isR&&REX.indexOf(p.id)>=0,
 title=isR?"Take it easy today":p.ev?(p.ev.title||a.n)+" at "+t12(p.ev.time):p.min+"-minute "+(RNOUN[p.id]||a.n.toLowerCase());
 RC.cur=p.id;
 var chk='<svg viewBox="0 0 24 24" width="16" height="16" fill="none" style="stroke:var(--acc)" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>',
 chips=c.today.map(function(x){var n=aOf(hid(x));return'<span class="dchip">'+chk+'<b>'+esc(n?n.n:x.n)+'</b><span>'+(x.min||1)+' min</span></span>'}).join("")+(c.rested?'<span class="dchip">'+chk+'<b>Rest day</b></span>':"");
 if(!chips)chips='<span class="dchip"><b>Nothing yet today</b><span>your first one counts</span></span>';
 return'<div class="tdyg"><div class="grt"><small>'+esc(date)+'</small><h1 class="lt">'+rcGreet(c.h)+'</h1><p>'+esc(rcCtxLine(c))+'</p></div>'+
 '<div class="hero" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')"><span class="hfg" aria-hidden="true">'+rcFig(a.id)+'</span><small class="hk">'+(p.ev?"On your calendar":"Suggested for you")+'</small>'+(!isR&&S.cfg&&S.cfg[p.id]?'<button class="hgear" aria-label="Change activity settings" onclick="setupFull(\''+p.id+'\')">⚙︎</button>':'')+
 '<div class="hb"><h2>'+esc(title)+'</h2><p class="hm">'+esc(why)+'</p></div>'+
 '<button class="hwhy" onclick="hWhy()">Why this? '+(ex?"WHO: 150 to 300 min a week.":"No source yet.")+'</button>'+
 '<div class="hact">'+(isR?'<button class="hgo" style="color:'+rcDark(g[0])+'" onclick="hRest()">Log a rest day</button>':'<button class="hgo" style="color:'+rcDark(g[0])+'" onclick="hStart(\''+p.id+'\','+p.min+')">Start</button>')+'<button class="hsw" onclick="hNext()">Something else</button></div></div>'+
 '<div class="tsf"><div class="tsh">Today so far</div><div class="dchips">'+chips+'</div></div></div>'}
function rcTile(id){var a=aOf(id),g=ART[id]||["#2a6f6f","#10303a"],live=busy()&&PARK.cur.id==id;return'<button class="tile tf" style="background:linear-gradient(180deg,'+g[0]+','+g[1]+')" onclick="setup(\''+id+'\')" aria-label="'+esc(a.n)+(live?', paused, tap to resume':'')+'">'+tileFig(id)+(live?'<i class="tpill">Paused</i>':'')+'<b>'+esc(a.n)+'</b></button>'}
function hAll(){RC.all=!RC.all;home(true)}
function hNext(){RC.skip++;home(true)}
function hStart(id,min){var go1=function(){setup(id);if(min&&sel&&!sel.open){sel.min=min;draw()}};if(busy())return askSwitch(go1,id);go1()}
function hRest(){var k=rcDay(Date.now());S.rest=S.rest||{};S.rest[k]=1;save();RC.skip=0;home(true)}
function hWhy(){var r=recommend(),c=r.ctx,p=r.list[RC.skip%Math.min(r.list.length,6)],g=c.goals,wx=S.wx||"auto",o=function(v,l){return'<button class="tx" style="padding:7px 12px;border-radius:14px;border:1px solid var(--line);margin:0 6px 6px 0;'+(wx==v?'background:var(--tint,#d4efe9);font-weight:600':'')+'" onclick="S.wx=\''+v+'\';save();hWhy();home(true)">'+l+'</button>'},
 gb=function(v){return'<button class="tx" style="padding:7px 12px;border-radius:14px;border:1px solid var(--line);margin:0 6px 6px 0;'+(g.week==v?'background:var(--tint,#d4efe9);font-weight:600':'')+'" onclick="rcGoals().week='+v+';save();hWhy();home(true)">'+v+'</button>'};
 sheet(shHead("Why this?")+'<p style="margin:4px 2px 10px">'+esc(p.R.length?p.R.join(". ")+".":"It fits the time of day and your recent activity.")+'</p>'+
 '<h3 class="gh">What Ponumika looks at</h3><div class="list"><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Time of day</span><small>When this activity usually fits, and when you tend to do it.</small></span></div><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Weather</span><small>'+(c.wx?"Using the preview weather below.":"Not connected in this preview. The iPhone app uses WeatherKit.")+'</small></span></div><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Your history</span><small>Recent sessions, usual times, and typical length.</small></span></div><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Goals and progress</span><small>'+Math.round(c.weekMin)+' of '+g.week+' active minutes this week.</small></span></div><div class="li" style="cursor:default"><span class="ltx"><span class="lt">Recovery</span><small>Strength gets 36 hours; hard days are followed by lighter ones.</small></span></div></div>'+
 '<h3 class="gh">Weekly active minutes goal</h3><div style="margin:0 16px">'+[90,150,200,300].map(gb).join("")+'</div><small class="gf">The WHO recommends 150 to 300 minutes of moderate activity a week for adults (<a href="https://doi.org/10.1136/bjsports-2020-102955" target="_blank" rel="noopener">Bull et al. 2020</a>). The activity-specific picks have no source yet; they come from your own habits.</small>'+
 '<h3 class="gh">Preview weather</h3><div style="margin:0 16px">'+o("auto","None")+o("mild","Mild")+o("cold","Cold")+o("rain","Rain")+o("hot","Hot")+'</div><small class="gf">Only for trying the engine here. Everything stays on this device.</small>')}
var _ag11=actGroups;actGroups=function(){var r=recommend(),alts=r.list.filter(function(x){return x.id!="rest"&&x.id!=RC.cur&&!busy()||busy()&&x.id!="rest"}).slice(0,2);
 return'<div class="tdyg"><div class="cah"><div class="tsh" style="margin:0">Or choose anything</div><button class="cal" onclick="hAll()">'+(RC.all?"Show less":"See all 20")+'</button></div>'+(RC.all?_ag11():'<div class="grid">'+alts.map(function(x){return rcTile(x.id)}).join("")+'</div>')+'</div>'};
var _home11=home;home=function(k){_home11(k);var h=document.querySelector("h1.lt");if(h&&h.textContent=="Today"&&document.querySelector(".grt"))h.parentNode.removeChild(h)};
