/* ===== v13: custom activities and a Calendar tab (schedule activities at times, days of the week, and particular dates) ===== */
var CUB=["str","run","walk","cyc","row","swim","ell","stairs","box","dance","yoga","clean","laundry","yard","cook","study","read","tasks","med","sleep"],CATN4=["Exercise","Home","Focus","On the go and rest"];
function cuL(){if(!S.custom)S.custom=[];return S.custom}
function cuReg(c){if(aOf(c.id))return;var b=aOf(c.base)||aOf("str");A.push({id:c.id,n:c.n,e:"",bpm:b.bpm||0,mode:"glance",sub:"Your activity",custom:1,cues:[[0,"start","Begin when you are ready."],[.5,"halfway","Halfway. Keep a steady pace."],[.97,"finish","Nearly done. Finish well."]]});
 if(BUD[c.base])BUD[c.id]=BUD[c.base];if(ART[c.base])ART[c.id]=ART[c.base];var cat=CATS[c.cat]||CATS[0];if(cat[1].indexOf(c.id)<0)cat[1].push(c.id);if(c.cat==0&&REX.indexOf(c.id)<0)REX.push(c.id)}
function cuUnreg(id){var i=A.findIndex(function(a){return a.id==id});if(i>=0)A.splice(i,1);CATS.forEach(function(c){var j=c[1].indexOf(id);if(j>=0)c[1].splice(j,1)});var k=REX.indexOf(id);if(k>=0)REX.splice(k,1);delete BUD[id];delete ART[id]}
cuL().forEach(cuReg);
var CU=null,CUFROM=false;
function shTop(){var p=document.querySelector('#sheet .shp');return p?p.scrollTop:0}
function shSet(t){var p=document.querySelector('#sheet .shp');if(p)p.scrollTop=t}
function lenCtl(v,fn,inp){return seg([[15,'15'],[30,'30'],[45,'45'],[60,'60']],v,fn)+'<div class="frow" style="margin-top:8px"><span class="fl">Custom</span><input class="fin" type="number" inputmode="numeric" min="1" max="600" step="5" value="'+v+'" aria-label="Custom minutes" onchange="'+inp+'"><small>min</small></div>'}
function cuForm(id){var c=id&&cuL().find(function(x){return x.id==id});CU=c?JSON.parse(JSON.stringify(c)):{id:"",n:"",cat:0,base:"yoga",min:45};var ex=c&&calL().find(function(x){return x.act==id});CU.sch=ex?{time:ex.time,rep:ex.rep,date:ex.date||iso(new Date()),days:ex.days.slice()}:null;CU.schOpen=false;cuDraw()}
function schTxt(e){return e?(e.rep=="once"?isoDate(e.date).toLocaleDateString(undefined,{month:"short",day:"numeric"}):e.rep=="daily"?"Every day":DORD.filter(function(x){return e.days.indexOf(x)>=0}).map(function(x){return DN[x]}).join(", "))+" · "+t12(e.time):"Unscheduled"}
function cuDraw(){var tp=shTop(),c=CU,gb=CUB.map(function(i){var a=aOf(i);return'<button class="cuf'+(c.base==i?" on":"")+'" aria-label="'+esc(a.n)+'" aria-pressed="'+(c.base==i)+'" onclick="CU.base=\''+i+'\';cuDraw()">'+tileFig(i)+'<small>'+esc(a.n)+'</small></button>'}).join("");
 sheet(shHead(c.id?"Edit activity":"New activity")+'<h3 class="gh">Name</h3><input class="fin" id="cun" placeholder="Judo, Tai chi, Painting class" value="'+esc(c.n)+'" oninput="CU.n=this.value" maxlength="40">'+
 '<h3 class="gh">Category</h3>'+seg(CATN4.map(function(n,i){return[i,n.replace("On the go and rest","Rest")]}),c.cat,"cuCat")+'<h3 class="gh">Usual length</h3>'+lenCtl(c.min,"cuMin","cuMin(this.value)")+'<div class="list" style="margin-top:8px"><label class="li ckr"><input type="checkbox" '+(c.open?"checked":"")+' onchange="CU.open=this.checked||undefined"><span class="lt">Open-ended, count elapsed time</span></label></div>'+
 '<h3 class="gh">Looks like</h3><div class="cug">'+gb+'</div><small class="gf">Your activity uses this stick figure and its colors. It runs as a simple timer with start, halfway and finish cues.</small>'+
  cuSchHtml()+'<div style="margin:18px 16px 0"><button class="pri" style="width:100%" onclick="cuSave()">Save</button></div>'+(c.id?'<div style="margin:10px 16px 0"><button class="tx" style="width:100%;color:var(--bad)" onclick="cuDel()">Delete activity</button></div>':''),cuDraw);shSet(tp)}
function cuSchHtml(){var c=CU;if(CUFROM)return"";var o=c.schOpen,h='<h3 class="gh">Schedule</h3><div class="list"><button class="li" aria-expanded="'+!!o+'" onclick="cuSchTog()"><span class="lic">🗓</span><span class="ltx"><span class="lt">Schedule this activity</span></span><span class="lv">'+esc(schTxt(c.sch))+'</span><span class="chv" aria-hidden="true">'+(o?"⌄":"›")+'</span></button></div>';
 if(o&&c.sch){var e=c.sch;h+='<h3 class="gh">Starts at</h3><div class="frow"><input class="fin" type="time" value="'+e.time+'" aria-label="Start time" onchange="CU.sch.time=this.value||CU.sch.time;cuDraw()"></div><h3 class="gh">Repeat</h3>'+seg([["once","Once"],["weekly","Weekly"],["daily","Daily"]],e.rep,"cuSchRep")+
 (e.rep=="once"?'<h3 class="gh">Date</h3><div class="frow"><input class="fin" type="date" value="'+e.date+'" aria-label="Date" onchange="CU.sch.date=this.value||CU.sch.date;cuDraw()"></div>':'')+
 (e.rep=="weekly"?'<h3 class="gh">On these days</h3><div class="list" role="group" aria-label="Days of the week">'+DORD.map(function(x){return'<label class="li ckr"><input type="checkbox" '+(e.days.indexOf(x)>=0?"checked":"")+' onchange="cuSchDay('+x+',this.checked)"><span class="lt">'+FULLD[x]+'</span></label>'}).join("")+'</div>':'')+'<small class="gf">Uses the length above. An activity has one schedule. Add a routine or other setup from the Calendar.</small><div style="margin:8px 16px 0"><button class="tx" style="width:100%;color:var(--bad)" onclick="cuSchOff()">Remove schedule</button></div>'}
 return h}
function cuSchTog(){if(!CU.schOpen){CU.schOpen=true;if(!CU.sch)CU.sch={time:"18:00",rep:"once",date:iso(new Date()),days:[new Date().getDay()]}}else CU.schOpen=false;cuDraw()}
function cuSchOff(){CU.sch=null;CU.schOpen=false;cuDraw()}
function cuSchRep(v){CU.sch.rep=v;cuDraw()}
function cuSchDay(x,on){var d=CU.sch.days,i=d.indexOf(x);if(on&&i<0)d.push(x);if(!on&&i>=0)d.splice(i,1)}
function cuCat(v){CU.cat=+v;cuDraw()}function cuMin(v){CU.min=Math.max(1,Math.min(600,Math.round(+v)||CU.min));cuDraw()}
function cuSave(){var n=(CU.n||"").trim();if(!n){var e=$id("cun");if(e)e.focus();return}CU.n=n;var l=cuL(),sch=CU.sch,o0=!!CU.id;delete CU.sch;delete CU.schOpen;if(sch&&sch.rep=="weekly"&&!sch.days.length)sch.days=[new Date().getDay()];
 if(CU.id){var o=l.find(function(x){return x.id==CU.id});cuUnreg(CU.id);Object.assign(o,CU)}else{CU.id="c_"+Date.now().toString(36);l.push(CU)}
 cuReg(CU);if(!CUFROM){var olds=calL().filter(function(x){return x.act==CU.id}),old=olds[0];S.cal=calL().filter(function(x){return x.act!=CU.id});
 if(sch){S.cal.push({id:old?old.id:"e_"+Date.now().toString(36),act:CU.id,title:old?old.title:"",time:sch.time,dur:CU.min,rep:sch.rep,date:sch.date,days:sch.days.slice(),note:old?old.note:"",cfg:old?old.cfg:undefined,skip:old&&old.rep==sch.rep?old.skip:[],from:sch.rep=="once"?sch.date:(old&&old.from)||iso(new Date())});calInit();if(sch.rep=="once"){var d0=isoDate(sch.date);CAL.y=d0.getFullYear();CAL.m=d0.getMonth();CAL.sel=sch.date}}}
 save();if(CUFROM){CUFROM=false;closeSheet();EV.act=CU.id;EV.cfg=null;if(!EV.id)EV.dur=CU.min;calDraw();return}closeSheet();if(PAGE=="cal")calTab();else if(PAGE=="more")moreTab();else if(PAGE=="today")home(true)}
function cuDel(){var id=CU.id;cuUnreg(id);S.custom=cuL().filter(function(x){return x.id!=id});S.cal=calL().filter(function(e){return e.act!=id});save();closeSheet();if(PAGE=="more")moreTab();else if(PAGE=="cal")calTab();else home(true)}
function cuList(){sheet(shHead("My activities")+(cuL().length?'<div class="list">'+cuL().map(function(c){return'<button class="li" onclick="cuForm(\''+c.id+'\')"><span class="ltx"><span class="lt">'+esc(c.n)+'</span><small>'+CATN4[c.cat]+' · '+c.min+' min · '+esc(schTxt(calL().find(function(x){return x.act==c.id})))+'</small></span><span class="chv" aria-hidden="true">›</span></button>'}).join("")+'</div>':'<p class="note" style="margin:18px 2px">None yet. Add things like judo, tai chi or a painting class.</p>')+'<div style="margin:16px 16px 0"><button class="pri" style="width:100%" onclick="cuForm()">+ New activity</button></div>',cuList)}
/* ---- calendar data ---- */
function calL(){if(!S.cal)S.cal=[];return S.cal}
function iso(d){d=new Date(d);return d.getFullYear()+"-"+("0"+(d.getMonth()+1)).slice(-2)+"-"+("0"+d.getDate()).slice(-2)}
function isoDate(s){var p=s.split("-");return new Date(+p[0],+p[1]-1,+p[2])}
function t12(t){var p=t.split(":"),h=+p[0],m=p[1];return(h%12||12)+":"+m+(h<12?" am":" pm")}
function calOn(e,s){if((e.skip||[]).indexOf(s)>=0)return false;if(e.rep=="once")return e.date==s;if(s<(e.from||"0000"))return false;if(e.rep=="daily")return true;return e.days.indexOf(isoDate(s).getDay())>=0}
function calOcc(s){return calL().filter(function(e){return calOn(e,s)}).sort(function(a,b){return a.time<b.time?-1:a.time>b.time?1:0})}
function calDone(e,s){return S.hist.some(function(h){return h.d&&iso(h.d)==s&&hid(h)==e.act})}
function calName(e){var a=aOf(e.act);return e.title||(a?a.n:"Activity")}
var CAL=null,DN=["Sun","Mon","Tue","Wed","Thu","Fri","Sat"],DORD=[1,2,3,4,5,6,0];
function calInit(){if(!CAL){var n=new Date();CAL={y:n.getFullYear(),m:n.getMonth(),sel:iso(n)}}}
function calTab(){if(!(run&&run.parked)){stop();run=null;mpUpd()}calInit();PAGE="cal";tbar("cal");
 var y=CAL.y,m=CAL.m,first=new Date(y,m,1),lead=(first.getDay()+6)%7,dim=new Date(y,m+1,0).getDate(),today=iso(new Date()),cells="",i;
 for(i=0;i<lead;i++)cells+='<span></span>';
 for(i=1;i<=dim;i++){var s=y+"-"+("0"+(m+1)).slice(-2)+"-"+("0"+i).slice(-2),n=calOcc(s).length;cells+='<button class="cd'+(s==CAL.sel?" sel":"")+(s==today?" td":"")+'" aria-label="'+esc(isoDate(s).toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric"}))+(n?", "+n+" scheduled":"")+'" onclick="CAL.sel=\''+s+'\';calTab()"><b>'+i+'</b><i'+(n?' class="on"':'')+'></i></button>'}
 var d=isoDate(CAL.sel),occ=calOcc(CAL.sel),isT=CAL.sel==today,now=new Date(),hm=("0"+now.getHours()).slice(-2)+":"+("0"+now.getMinutes()).slice(-2);
 var ag=occ.length?'<div class="list">'+occ.map(function(e){var a=aOf(e.act),dn=calDone(e,CAL.sel),rep=e.rep=="once"?"One time":e.rep=="daily"?"Every day":"Every "+DORD.filter(function(x){return e.days.indexOf(x)>=0}).map(function(x){return DN[x]}).join(", ");
  return'<div class="li" style="cursor:default"><span class="ctm">'+t12(e.time).replace(" ","<br>")+'</span><button class="ltx cbt" onclick="calEdit(\''+e.id+'\')"><span class="lt">'+esc(calName(e))+'</span><small>'+(e.open?'Open-ended':e.dur+' min')+' · '+rep+(evSum(e)?' · '+esc(evSum(e)):'')+(e.note?' · '+esc(e.note):'')+'</small></button>'+(dn?'<span class="cdn">Done</span>':(isT&&a?'<button class="tx" onclick="calGo(\''+e.act+'\',\''+e.id+'\')">Start</button>':''))+'</div>'}).join("")+'</div>':'<p class="note" style="margin:14px 4px">Nothing scheduled. Add a class, a regular workout or anything you want on the calendar.</p>';
 $('<h1 class="lt">Calendar</h1><div class="cmh"><button class="ib" aria-label="Previous month" onclick="calMo(-1)">‹</button><b>'+first.toLocaleDateString(undefined,{month:"long",year:"numeric"})+'</b><button class="ib" aria-label="Next month" onclick="calMo(1)">›</button><button class="tx" onclick="calToday()">Today</button></div>'+
 '<div class="cwk">'+DORD.map(function(x){return'<span>'+DN[x].slice(0,1)+'</span>'}).join("")+'</div><div class="cgr">'+cells+'</div>'+
 '<div class="cah2"><h3 class="gh" style="margin:0">'+esc(d.toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric"}))+'</h3><button class="tx" onclick="calNew()">+ Schedule</button></div>'+ag+
 grp("",[li("＋","New activity",null,"","cuForm()"),li("✎","My activities",null,String(cuL().length),"cuList()")]))}
function calMo(k){CAL.m+=k;if(CAL.m<0){CAL.m=11;CAL.y--}if(CAL.m>11){CAL.m=0;CAL.y++}calTab()}
function calToday(){CAL=null;calTab()}
var _hs13=hStart;
function calGo(id,eid){var e=calL().find(function(x){return x.id==eid}),f=function(){
 if(e&&(e.cfg||e.open)){_setup12(id);var c=e.cfg||{sel:{}};for(var k in c.sel)sel[k]=c.sel[k];if(e.open&&id!="str"&&id!="yoga")sel.open=true;
  if(id=="str"){if(c.pg&&GOALS[c.pg])PL.goal=c.pg;if(c.pl){PL.items=cp(c.pl);PL.items.forEach(function(it){it.done=[]});PL.src=c.src||""}}
  if(id=="yoga"&&c.yp){YP.items=cp(c.yp);YP.rid=c.rid||null}
  if(id!="str"&&id!="yoga"&&!isIv()&&!sel.open&&e.dur)sel.min=e.dur;PAGE="calgo";go()}
 else _hs13(id,e?e.dur:undefined)};
 if(busy())return askSwitch(f,id);f()}
hStart=function(id,min){var s=iso(new Date()),n=new Date(),cur0=n.getHours()*60+n.getMinutes(),ev=calOcc(s).find(function(e){var p=e.time.split(":"),dt=+p[0]*60+ +p[1]-cur0;return e.act==id&&!calDone(e,s)&&dt<=90&&dt>=-e.dur});if(ev)calGo(id,ev.id);else _hs13(id,min)};
/* ---- schedule form ---- */
var EV=null;
function calNew(){calInit();EV={id:"",act:"yoga",title:"",time:"18:00",dur:60,rep:"once",date:CAL.sel,days:[isoDate(CAL.sel).getDay()],note:""};calDraw()}
function calEdit(id){var e=calL().find(function(x){return x.id==id});EV=JSON.parse(JSON.stringify(e));EV.occ=CAL.sel;calDraw()}
var FULLD=["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"];
function evSum(e){var c=e.cfg;return c&&c.sum?c.sum:""}
function calDraw(){var tp=shTop(),e=EV,opts=A.map(function(a){return'<option value="'+a.id+'"'+(a.id==e.act?" selected":"")+'>'+esc(a.n)+'</option>'}).join("")+'<option value="__new">＋ New activity…</option>',a0=aOf(e.act),
 tmpl=grp("",[li("⚙️",(a0?a0.n:"Activity")+" setup",e.act=="str"?"Routine, exercises, audio":e.act=="yoga"?"Routine, poses, audio":"Audio, voice, options",e.cfg?(e.cfg.sum||"Customized"):"Default","schedSetup()")]);
 sheet(shHead(e.id?"Edit schedule":"Schedule")+'<h3 class="gh">Activity</h3><select class="fin" id="evact" onchange="evAct(this.value)">'+opts+'</select>'+tmpl+
 '<h3 class="gh">Title (optional)</h3><input class="fin" placeholder="Yoga class at the studio" value="'+esc(e.title)+'" oninput="EV.title=this.value" maxlength="50">'+
 '<h3 class="gh">Starts at</h3><div class="frow"><input class="fin" type="time" value="'+e.time+'" aria-label="Start time" onchange="EV.time=this.value||EV.time"></div>'+
 '<h3 class="gh">Length</h3>'+lenCtl(e.dur,"evDur","evDur(this.value)")+'<div class="list" style="margin-top:8px"><label class="li ckr"><input type="checkbox" '+(e.open?"checked":"")+' onchange="EV.open=this.checked||undefined"><span class="lt">Open-ended, count elapsed time</span></label></div>'+
 '<h3 class="gh">Repeat</h3>'+seg([["once","Once"],["weekly","Weekly"],["daily","Daily"]],e.rep,"evRep")+
 (e.rep=="once"?'<h3 class="gh">Date</h3><div class="frow"><input class="fin" type="date" value="'+e.date+'" aria-label="Date" onchange="EV.date=this.value||EV.date"></div>':'')+
 (e.rep=="weekly"?'<h3 class="gh">On these days</h3><div class="list" role="group" aria-label="Days of the week">'+DORD.map(function(x){return'<label class="li ckr"><input type="checkbox" '+(e.days.indexOf(x)>=0?"checked":"")+' onchange="evDay('+x+',this.checked)"><span class="lt">'+FULLD[x]+'</span></label>'}).join("")+'</div>':'')+
 '<h3 class="gh">Notes (optional)</h3><input class="fin" placeholder="Studio on Elm St, bring mat" value="'+esc(e.note)+'" oninput="EV.note=this.value" maxlength="60">'+
 '<div style="margin:18px 16px 0"><button class="pri" style="width:100%" onclick="evSave()">Save</button></div>'+
 (e.id?(e.rep!="once"?'<div style="margin:10px 16px 0"><button class="tx" style="width:100%" onclick="evSkip()">Skip '+esc(isoDate(e.occ||CAL.sel).toLocaleDateString(undefined,{month:"short",day:"numeric"}))+' only</button></div>':'')+'<div style="margin:6px 16px 0"><button class="tx" style="width:100%;color:var(--bad)" onclick="evDel()">'+(e.rep=="once"?"Delete":"Delete all")+'</button></div>':''),calDraw);shSet(tp)}
function evDur(v){EV.dur=Math.max(1,Math.min(600,Math.round(+v)||EV.dur));calDraw()}
function evAct(v){if(v=="__new"){CUFROM=true;cuForm();return}EV.act=v;EV.cfg=null;var c=cuL().find(function(x){return x.id==v});if(!EV.id){EV.dur=c?c.min:v=="yoga"?60:v=="str"?45:EV.dur;EV.open=c&&c.open||undefined}calDraw()}
function evRep(v){EV.rep=v;if(v=="weekly"&&!EV.days.length)EV.days=[isoDate(EV.date||CAL.sel).getDay()];calDraw()}
function evDay(x,on){var i=EV.days.indexOf(x);if(on&&i<0)EV.days.push(x);if(!on&&i>=0)EV.days.splice(i,1)}
/* ---- an activity is the template: its own setup page, saved with the schedule ---- */
var SCHED=false,SCH_KEEP=null;
function cp(o){return JSON.parse(JSON.stringify(o))}
function schedSetup(){var id=EV.act;if(busy()&&(id=="str"||id=="yoga")){var m=document.getElementById("evmsg");if(!m){m=document.createElement("p");m.id="evmsg";m.className="note";m.style.margin="6px 18px";m.textContent="Finish or stop the paused activity first to set this one up.";var q=document.querySelector("#sheet .shp .list");if(q)q.after(m)}return}
 SCH_KEEP={pl:cp(PL.items),src:PL.src,goal:PL.goal,yp:cp(YP.items),rid:YP.rid};SCHED=true;closeSheet();setup(id,true);var c=EV.cfg;
 if(c){for(var k in c.sel)sel[k]=c.sel[k];if(id=="str"){if(c.pg&&GOALS[c.pg])PL.goal=c.pg;if(c.pl){PL.items=cp(c.pl);PL.src=c.src||""}}if(id=="yoga"&&c.yp){YP.items=cp(c.yp);YP.rid=c.rid||null}}
 else if(id!="str"&&!sel.open&&!isIv())sel.min=EV.dur;
 draw()}
function schedSave(){var id=cur.id,sn=cfgSnap(),c={sel:sn.sel,pg:sn.pg};
 if(id=="str"){c.pl=cp(PL.items);c.src=PL.src;c.sum=(PL.items.length?PL.items.length+" exercises":"Suggested workout")+(PL.src&&/^(My routine|Suggested)/.test(PL.src)?"":"")}
 else if(id=="yoga"){c.yp=cp(YP.items);c.rid=YP.rid;c.sum=YP.items.length+" poses"}
 else c.sum=lenVal()+" · "+audVal();
 EV.cfg=c;if(id!="str"&&!isIv()&&!sel.open&&sel.min)EV.dur=sel.min;schedEnd()}
function schedEnd(){SCHED=false;if(SCH_KEEP){PL.items=SCH_KEEP.pl;PL.src=SCH_KEEP.src;PL.goal=SCH_KEEP.goal;YP.items=SCH_KEEP.yp;YP.rid=SCH_KEEP.rid;SCH_KEEP=null}var e=EV;calTab();EV=e;calDraw()}
var _sp13=setupPage;setupPage=function(){_sp13();var sb=document.querySelector(".startbar");
 if(cur&&(cur.id=="str"||cur.id=="yoga")&&sb){var nm=cur.id=="str"?(PL.src||"Pick a saved routine or a program"):(YP.rid?"Built-in routine":"Pick a saved or built-in routine");(document.querySelector(".hero.sm")||sb).insertAdjacentHTML(document.querySelector(".hero.sm")?"afterend":"beforebegin",grp("",[li("📋","Choose a routine",esc(nm),"","rtSheet()")]))}
 if(SCHED&&sb){sb.innerHTML='<button class="pri" onclick="schedSave()">Save to schedule</button>';document.querySelectorAll('.nav .ib[onclick="home()"]').forEach(function(b){b.setAttribute("onclick","schedEnd()")})}};
function rtSheet(){var y=cur.id=="yoga",L=lbS(),mine=y?L.yr:L.xr,h=shHead("Choose a routine");
 h+='<h3 class="gh">My routines</h3>'+(mine.length?'<div class="list">'+mine.map(function(r,i){return li("📋",esc(r.n),r.items.length+(y?" poses":" exercises"),"","rtMine("+i+")")}).join("")+'</div>':'<p class="note" style="margin:6px 18px">None yet. Build one in More, Your libraries.</p>');
 h+='<h3 class="gh">Built in</h3><div class="list">'+(y?YRT.map(function(r){return li("🧘",esc(r.n),null,"","rtYoga(&quot;"+r.id+"&quot;)")}).join(""):PROG.map(function(p,i){return p.sessions.map(function(s,j){return li("🏋️",esc(p.n+(p.sessions.length>1?" · "+s.n:"")),p.lv+" · "+p.dpw+" days/week","","rtProg("+i+","+j+")")}).join("")}).join(""))+'</div>';sheet(h,rtSheet)}
function rtMine(i){var y=cur.id=="yoga",r=(y?lbS().yr:lbS().xr)[i];
 if(y){YP.rid=null;YP.items=r.items.map(function(x){return{p:x.p,f:null,h:x.h,sd:"none",r:1,c:"",s:r.n}})}
 else{PL.items=r.items.filter(function(x){return X(x.id)}).map(function(x){var e=X(x.id);return{id:x.id,sets:x.sets,reps:[x.r0,x.r1],rest:e.mc=="compound"?120:75,u:e.cat=="stretching"?"s":undefined,done:[]}});PL.src="My routine · "+r.n}
 closeSheet();draw()}
function rtYoga(id){yLoad(id);closeSheet();draw()}
function rtProg(i,j){loadProg(i,j);closeSheet();draw()}
function evSave(){var e=EV;if(e.rep=="weekly"&&!e.days.length)return;if(cuL().some(function(c){return c.id==e.act}))S.cal=calL().filter(function(x){return x.act!=e.act||x.id==e.id});var o={id:e.id||"e_"+Date.now().toString(36),act:e.act,title:(e.title||"").trim(),time:e.time,dur:e.dur,open:(e.open&&e.act!="str"&&e.act!="yoga")||undefined,rep:e.rep,date:e.date,days:e.days.slice(),note:(e.note||"").trim(),cfg:e.cfg||undefined,skip:e.skip||[],from:e.from||(e.rep=="once"?e.date:iso(new Date()))},l=calL(),i=l.findIndex(function(x){return x.id==o.id});if(i>=0)l[i]=o;else l.push(o);
 if(o.rep=="once")CAL=null;save();closeSheet();if(PAGE=="cal"){calInit();if(o.rep=="once"){var d=isoDate(o.date);CAL.y=d.getFullYear();CAL.m=d.getMonth();CAL.sel=o.date}calTab()}else home(true)}
function evSkip(){var l=calL(),e=l.find(function(x){return x.id==EV.id});if(e){(e.skip=e.skip||[]).push(EV.occ||CAL.sel);save()}closeSheet();calTab()}
function evDel(){S.cal=calL().filter(function(x){return x.id!=EV.id});save();closeSheet();calTab()}
/* ---- tab bar ---- */
TBI.cal=svgI('<rect x="4" y="5" width="16" height="15" rx="2.5"/><path d="M4 10h16M9 3v4M15 3v4"/>');
tbar=function(a){var el=$id("tb");if(!el){el=document.createElement("nav");el.id="tb";el.setAttribute("aria-label","Sections");document.body.appendChild(el)}
 el.style.display="flex";el.innerHTML=[["today","Today","home()"],["cal","Calendar","calTab()"],["prog","Progress","prog()"],["more","More","moreTab()"]].map(function(t){return'<button class="tbb'+(a==t[0]?" on":"")+'"'+(a==t[0]?' aria-current="page"':"")+' onclick="'+t[2]+'">'+TBI[t[0]]+'<span>'+t[1]+'</span></button>'}).join("");$id("app").classList.add("hastb")};
/* ---- Today: scheduled items lead the suggestions ---- */
var _rcScore13=rcScore;rcScore=function(id,c){var r=_rcScore13(id,c),s=iso(c.now),n=new Date(c.now),cur=n.getHours()*60+n.getMinutes();
 calOcc(s).forEach(function(e){if(e.act!=id||calDone(e,s))return;var p=e.time.split(":"),st=+p[0]*60+ +p[1],dt=st-cur;if(dt<=90&&dt>=-e.dur){r.s+=4;r.ev=e;r.R.unshift("On your calendar at "+t12(e.time))}});return r};
var _rec13=recommend;recommend=function(now){var r=_rec13(now);r.list.forEach(function(x){if(x.ev)x.min=x.ev.dur});r.list.sort(function(a,b){return b.s-a.s});return r};
var _home13=home;
var _moreTab13=moreTab;moreTab=function(){_moreTab13();var h=document.querySelector("h1.lt");if(!h)return;var t=document.createElement("div");t.innerHTML=grp("Your activities",[li("＋","New activity","Judo, tai chi, a painting class",String(cuL().length),"cuList()")]);var nx=h.nextSibling;while(t.firstChild)h.parentNode.insertBefore(t.firstChild,nx)};
