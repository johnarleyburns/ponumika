/* ===== v12: remembered activity defaults (skip setup after the first run), live settings during an activity, "Activity settings" everywhere ===== */
var SETREM=true;
function cfgS(){if(!S.cfg)S.cfg={};return S.cfg}
function cfgSnap(){var o={};["open","amb","sp","bk","pr","ms","ex","iv","min","au","pk","kp"].forEach(function(k){if(sel[k]!==undefined)o[k]=sel[k]});return{sel:o,pg:cur.id=="str"?PL.goal:undefined}}
function cfgApply(id){var c=cfgS()[id];if(!c)return;for(var k in c.sel)sel[k]=c.sel[k];if(id=="str"&&c.pg&&GOALS[c.pg])PL.goal=c.pg}
var _setup12=setup;setup=function(id,force){if(busy()){_setup12(id);return}SETREM=true;
 if(!force&&cfgS()[id]){_setup12(id);cfgApply(id);go();return}_setup12(id)};
function setupFull(id){setup(id,true)}
var _go12=go;go=function(){if(PAGE=="setup"&&cur){if(SETREM)cfgS()[cur.id]=cfgSnap();else delete cfgS()[cur.id];save()}_go12()};
var _sp12=setupPage;setupPage=function(){_sp12();var b=document.querySelector(".startbar");if(b)b.innerHTML='<label class="rem"><input type="checkbox" id="remcb" '+(SETREM?"checked":"")+' onchange="SETREM=this.checked"> <span>Use these settings next time</span></label><button class="pri" onclick="go()">Start</button>'};
function hStart(id,min){var go1=function(){setup(id);if(!cfgS()[id]&&min&&sel&&!sel.open){sel.min=min;draw()}};if(busy())return askSwitch(go1,id);go1()}
/* ---- live changes while an activity runs ---- */
function liveOn(){return run&&!run.fin&&cur}
function liveCues(){if(!liveOn()||cur.id=="str"||!cur.cues)return;var tot=sel.min*60,op=!!sel.open&&!isIv(),base=op?1800:tot,reps=op?8:1;if(op)tot=base*reps;
 if(isIv()){var hp=hiitP(sel.pr);run.tot=hp.tot;run.cues=hp.cues.map(function(q){q.d=q.t<run.el?1:0;return q});run.cur=null;view();return}
 run.open=op;run.tot=tot;run.cues=[].concat.apply([],Array.apply(null,Array(reps)).map(function(_,k){return cur.cues.map(function(c,i){var x=exo(i,c[2]),t=c[0]*base+k*base;return{t:t,k:c[1],x:x[0],s:x[1]?undefined:SRC[(CITE[cur.id]||[])[i]],skip:skp(c[1],i),d:t<run.el?1:0}})}));run.cur=null;view()}
function liveAu(){if(!liveOn())return;try{clearInterval(run.mt)}catch(e){}if(ac){try{ac.close()}catch(e){}ac=null;mus=null}raStop();run.mix=null;run.aud=true;run.slAt=0;
 if(sel.au=="music"){run.mix=buildMix();run.ti=0}
 if(sel.au=="amb")ambStart(sel.amb);else if(sel.au=="music"&&(cur.bpm||sel.pk))music(run.mix[0].bpm);else if(cur.id=="drive")music(60);
 if(run.paused&&ac)ac.suspend();mpKey="";mpUpd();var e=$id("au");if(e)e.textContent=auLabel()}
var _setAu12=setAu;setAu=function(v){var was=sel.au;_setAu12(v);if(liveOn()&&v!=was)liveAu();cfgKeep()};
var _pick12=pick;pick=function(k,v){_pick12(k,v);if(!liveOn())return;if(k=="amb"||k=="pk")liveAu();else if(k=="bk"||k=="sp"){raStop();mpKey="";mpUpd()}else if(k=="ex")liveCues();cfgKeep()};
var _setLen12=setLen;setLen=function(m){_setLen12(m);if(liveOn())liveCues();cfgKeep()};
var _setPr12=setPr;setPr=function(i){_setPr12(i);if(liveOn())liveCues()};
function cfgKeep(){if(liveOn()&&cfgS()[cur.id]){cfgS()[cur.id]=cfgSnap();save()}}
/* ---- the gear on every run screen ---- */
function injGear(){if(!liveOn()||run.parked)return;var nr=document.querySelector(".nav .nr");if(nr&&!document.getElementById("actgear"))nr.insertAdjacentHTML("afterbegin",'<button class="ib" id="actgear" aria-label="Activity settings" onclick="actSet()">⚙︎</button>')}
["view","renderStr","yView","bView"].forEach(function(n){var f=window[n];if(typeof f!="function")return;window[n]=function(){var r=f.apply(this,arguments);injGear();return r}});
function actSet(){var isS=cur.id=="str",isY=cur.id=="yoga",isB=cur.id=="box",e=!isY&&!isB&&cur.ex&&cur.ex[sel.ex||0],rows=[],more=[],on=!!cfgS()[cur.id];
 if(IVA.indexOf(cur.id)>=0)rows.push(li("⚡","Format",null,sel.iv?"Intervals":"Steady","fmtSheet()"));
 if(!isS&&!isY&&!isB)rows.push(li("⏱",isIv()?"Protocol":"Length",null,esc(lenVal()),"lenSheet()"));
 rows.push(li("🎧","Audio",null,audVal(),"audSheet()"));
 if(cur.id=="med")rows.push(li("🔔","Guidance",null,medVal(),"medSheet()"));
 if(e)rows.push(li("📝",cur.wl?"Task type":"Routine",esc(e[4]||""),esc(e[0]),"routineSheet()"));
 more.push(li("🗣","Voice guidance",null,voiceOn()?"On":"Off","voiceToggle();actSet()"));more.push(li("🏃","Cartoon animation",null,animOn()?"On":"Off","animToggle();actSet()"));more.push(li("🗣","Coaching style",null,TFN[S.pref.tf],"coachSheet()"));
 if(HRACT.indexOf(cur.id)>=0)more.push(li("❤️","Heart-rate zones",null,"max "+S.hr.max,"hrSheet()"));
 if(!isS&&!isY&&cur.id!="med")more.push(li("💡","Tips and sources",null,cur.cues.length+" tips","tipsSheet()"));
 sheet(shHead("Activity settings")+'<small class="gf">Changes apply right now. Pause first if you like.</small>'+grp("",rows)+grp("",more)+grp("",[li("↺","Skip setup next time",on?"Starts with these settings":"Setup opens each time",on?"On":"Off","actDef()")]),actSet)}
function actDef(){var id=cur.id;if(cfgS()[id])delete cfgS()[id];else cfgS()[id]=cfgSnap();save();actSet()}
/* ---- More: activity defaults ---- */
function defSheet(){var ids=Object.keys(cfgS()).filter(function(i){return aOf(i)});sheet(shHead("Activity defaults")+'<small class="gf">Activities that skip setup and start with their saved settings. Open an activity and tap the gear to change anything while it runs.</small>'+(ids.length?'<div class="list">'+ids.map(function(i){var a=aOf(i);return'<div class="li" style="cursor:default"><span class="lic">'+a.e+'</span><span class="ltx"><span class="lt">'+esc(a.n)+'</span></span><button class="tx" onclick="closeSheet();setupFull(\''+i+'\')">Edit setup</button><button class="tx" onclick="delete cfgS()[\''+i+'\'];save();defSheet()">Reset</button></div>'}).join("")+'</div>':'<p class="note" style="margin:18px 2px">None yet. The first time you start an activity, leave "Use these settings next time" checked.</p>'),defSheet)}
var _moreTab12=moreTab;moreTab=function(){_moreTab12();var h=document.querySelector("h1.lt");if(!h)return;var t=document.createElement("div");t.innerHTML=grp("Activities",[li("↺","Activity defaults","Which activities skip setup",String(Object.keys(cfgS()).length),"defSheet()")]);var nx=h.nextSibling;while(t.firstChild)h.parentNode.insertBefore(t.firstChild,nx)};
