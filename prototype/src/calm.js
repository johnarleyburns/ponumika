/* ===== calm.js: the "Wizard of Oz" pass. One big button per moment, almost no text, the stick figure everywhere.
   Everything that existed is still here, one gesture deeper: long-press / the ⋯ button for options, ⓘ for sources,
   More for libraries, coach, sound, data and settings. Loaded last so it only changes presentation. ===== */
function pgAttr(){try{document.body.dataset.pg=PAGE;if(PAGE!="run")document.body.dataset.sr=""}catch(e){}}
var _tbarC=tbar;tbar=function(a){var r=_tbarC(a);pgAttr();return r};
var _noTbC=noTb;noTb=function(){_noTbC();pgAttr()};
/* ---------- one-tap start: no setup page unless you ask ---------- */
var _setupC=setup;
function begin(id,min){var go1=function(){_setupC(id);cfgApply(id);if(min&&sel&&!sel.open)sel.min=min;go()};
 if(busy()){if(PARK.cur.id==id){resumeRun();return}askSwitch(go1,id);return}go1()}
setup=function(id,force){if(force){_setupC(id,true);return}begin(id)};
hStart=function(id,min){begin(id,min)};
SETREM=true;
var _goC=go;go=function(){if(cur&&sel&&cfgS){cfgS()[cur.id]=cfgSnap();save()}_goC()};
/* ---------- Today ---------- */
function cmGo(id,min){begin(id,min)}
function cmFig(id){return'<span class="cmfig" aria-hidden="true">'+rcFig(id)+'</span>'}
home=function(k){if(!(k===true||(run&&run.parked))){stop();run=null;PARK=null}mpUpd();PAGE="today";tbar("today");
 var r=recommend(),c=r.ctx,L=r.list,d=new Date(c.now),date=d.toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric"}),
 wx=c.wx?'<span class="cmwx">'+(c.wx.c=="rain"?"🌧":c.wx.t<40?"❄️":c.wx.t>90?"🔥":"☀️")+" "+esc(rcTemp(c.wx.t))+"</span>":"",
 hero="",tot=0;
 c.today.forEach(function(x){tot+=x.min||0});
 if(busy()){var pc=PARK.cur,g0=ART[pc.id]||["#2a6f6f","#10303a"];RC.cur=pc.id;
  hero='<div class="cmhero" style="background:linear-gradient(160deg,'+g0[0]+','+g0[1]+')">'+cmFig(pc.id)+'<div class="cmt"><h2>'+esc(pc.n)+'</h2><span>'+fmt(run.el)+'</span></div><button class="cmgo" style="color:'+rcDark(g0[0])+'" onclick="resumeRun()">Resume</button></div>'}
 else if(L.length){var i=RC.skip%Math.min(L.length,6),p=L[i],isR=p.id=="rest",a=isR?{n:"Rest day",e:"",id:"sleep"}:aOf(p.id),g=ART[a.id]||["#2a6f6f","#10303a"];RC.cur=p.id;
  var sub=isR?"You earned it":p.ev?t12(p.ev.time):(p.id=="str"?"":p.min+" min"),ttl=p.ev&&p.ev.title?p.ev.title:a.n;
  hero='<div class="cmhero" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')">'+
   '<div class="cmtools"><button class="cmi" aria-label="Why this" onclick="hWhy()">ⓘ</button><button class="cmi" aria-label="Something else" onclick="hNext()">⇄</button>'+(isR?'':'<button class="cmi" aria-label="Options" onclick="optSheet(\''+p.id+'\')">⋯</button>')+'</div>'+
   cmFig(a.id)+'<div class="cmt"><h2>'+esc(ttl)+'</h2>'+(sub?'<span>'+esc(sub)+'</span>':"")+'</div>'+
   (isR?'<button class="cmgo" style="color:'+rcDark(g[0])+'" onclick="hRest()">Log rest</button>':'<button class="cmgo" data-id="'+p.id+'" style="color:'+rcDark(g[0])+'" onclick="cmGo(\''+p.id+'\','+(p.min||0)+')">Start</button>')+'</div>'}
 var alts=L.filter(function(x){return x.id!="rest"&&x.id!=RC.cur}).slice(0,2);
 $('<div class="cm"><div class="cph"><small>'+esc(date)+wx+'</small><h1 class="lt">'+rcGreet(c.h)+'</h1></div>'+hero+
  (RC.all?'<div class="tdyg">'+_ag11()+'</div>':'<div class="grid cmalt">'+alts.map(function(x){return rcTile(x.id)}).join("")+'</div>')+
  '<div class="cmfoot"><button class="cal" onclick="hAll()">'+(RC.all?"Show less":"All activities")+'</button>'+(tot?'<button class="cal" onclick="prog()">'+Math.round(tot)+' min today</button>':"")+'</div></div>')};
/* long-press (or right-click) any Start or tile for its options */
(function(){var T=null,LP=false;
 function idOf(el){var t=el.closest&&el.closest(".tile,.cmgo");if(!t)return null;if(t.dataset&&t.dataset.id)return t.dataset.id;var m=/setup\('([a-z]+)'/.exec(t.getAttribute("onclick")||"");return m?m[1]:null}
 document.addEventListener("pointerdown",function(e){LP=false;var id=idOf(e.target);if(!id||PAGE!="today")return;clearTimeout(T);T=setTimeout(function(){LP=true;optSheet(id)},480)},true);
 ["pointerup","pointercancel","pointermove"].forEach(function(n){document.addEventListener(n,function(){clearTimeout(T)},true)});
 document.addEventListener("click",function(e){if(LP){LP=false;e.stopPropagation();e.preventDefault()}},true);
 document.addEventListener("contextmenu",function(e){var id=idOf(e.target);if(id&&PAGE=="today"){e.preventDefault();optSheet(id)}},true)})();
/* ---------- options: three things, then "More" ---------- */
var OPTID=null;
function optSheet(id){if(busy())return;var a=aOf(id);if(!a)return;cur=a;sel=initSel(id,S.last.id==id?S.last:{});cfgApply(id);OPTID=id;optDraw()}
function optSave(){cfgS()[OPTID]=cfgSnap();save()}
function optDraw(){var a=cur,isS=a.id=="str",isY=a.id=="yoga",isB=a.id=="box",iv=isIv(),g=ART[a.id]||["#2a6f6f","#10303a"],
 box=isB?'<div class="oprow"><b>Routine</b>'+seg([["am","Amateur"],["pro","Pro"],["custom","Custom"]],S.bx.r,"optBx")+'</div><div class="oprow"><b>Round</b>'+seg([["120","2 min"],["180","3 min"]],String(S.bx.rt),"optBt")+'</div><div class="oprow"><b>Rest</b>'+seg([["30","30 s"],["60","1 min"]],String(S.bx.rs),"optBs")+'</div>':"",
 lens=(isS||isY||isB||a.id=="med"||iv)?"":'<div class="oprow"><b>Length</b>'+seg([["15","15"],["30","30"],["45","45"],["60","60"],["0","∞"]],sel.open?"0":String(sel.min),"optLen")+'</div>',
 au=[["music","Music"]];if(AMBA.indexOf(a.id)>=0)au.push(["amb","Calm"]);au.push(["book","Book"],["pod","Talk"],["none","Quiet"]);
 sheet('<div class="ophead" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')">'+cmFig(a.id)+'<h2>'+esc(a.n)+'</h2></div>'+lens+box+
  '<div class="oprow"><b>With</b>'+seg(au,sel.au,"optAu")+'</div>'+
  '<div class="opmore"><button class="tx" onclick="closeSheet();setup(\''+a.id+'\',true)">More options</button></div>'+
  '<button class="pri opgo" onclick="closeSheet();cmGo(\''+a.id+'\',0)">Start</button>',optDraw)}
function optBx(v){bxSet('r',v);if(v=='custom'){closeSheet();bxSheet('c')}else optDraw()}function optBt(v){bxSet('t',+v)}function optBs(v){bxSet('s',+v)}
function optLen(v){if(v=="0"){sel.open=true;sel.min=30}else{sel.open=false;sel.min=+v}optSave();optDraw()}
function optAu(v){sel.au=v;optSave();optDraw()}
/* ---------- run: figure, time, one line, one button ---------- */
function rvInit(){var ok=PAGE=="run"&&$id("buddy")&&$id("cue")&&$id("pz");if(!ok){if(document.body.dataset.rv=="1")document.body.dataset.rv="";return false}
 if(document.body.dataset.rv=="1"&&$id("pz").className=="cmpz")return true;document.body.dataset.rv="1";
 var g=ART[cur.id]||["#2a6f6f","#10303a"],b=$id("buddy");if(b)b.style.cssText="position:relative;overflow:hidden";
 document.documentElement.style.setProperty("--rv1",g[0]);document.documentElement.style.setProperty("--rv2",g[1]);
 var f=document.querySelector("button[onclick='done()']");if(f){f.textContent="End";f.className="cmend"}
 $id("pz").className="cmpz";return true}
var _viewC=view;view=function(){_viewC();rvInit()};
var _updC=upd;upd=function(){_updC();if(!rvInit())return;var c=$id("cue"),q=run&&run.cur;if(!c)return;
 var key=q?q.x:"";if(c.dataset.k===key&&c.firstChild&&c.firstChild.className=="cx")return;if(!q&&!c.innerHTML)return;c.dataset.k=key;
 c.innerHTML=q?'<span class="cx">'+esc(q.x)+'</span><button class="ci" aria-label="Source" onclick="cueSrc()">ⓘ</button>':"";c.classList.toggle("empty",!q)};
function cueSrc(){var q=run&&run.cur;if(!q)return;sheet(shHead("Source")+'<div class="card"><p>'+esc(q.x)+'</p><small>'+srcLine(q.s)+'</small></div>')}
/* the pause button label is rewritten by pause(); keep it short */
var _pauseC=pause;pause=function(){_pauseC();var z=$id("pz");if(z)z.textContent=run&&run.paused?"Resume":"Pause"};
/* ---------- summary: a smile, one line, Done ---------- */
var _doneR=doneRender;doneRender=function(o){_doneR(o);var app=$id("app"),h=app.querySelector("h1.lt");if(!h)return;
 var line=app.querySelector(".card p");var big=document.createElement("div");big.className="cmsum";var gs=ART[cur.id]||["#2a6f6f","#10303a"];big.style.background="linear-gradient(160deg,"+gs[0]+","+gs[1]+")";big.innerHTML=cmFig(cur.id)+'<h1 class="lt">Nice.</h1><p>'+(line?line.textContent:"")+'</p>';
 var firstCard=h.nextElementSibling;h.replaceWith(big);if(firstCard&&firstCard.classList.contains("card"))firstCard.remove();
 var n=null;app.querySelectorAll("h3.gh").forEach(function(x){if(!n&&/^Notes$/.test(x.textContent))n=x});var btn=app.querySelector("button.pri");
 if(n&&btn){var d=document.createElement("details");d.className="dis cmmore";d.innerHTML='<summary><span>More</span></summary><div class="disb"></div>';var box=d.querySelector(".disb"),x=n;while(x&&x!==btn){var nx=x.nextElementSibling;box.appendChild(x);x=nx}btn.parentNode.insertBefore(d,btn)}};
/* ---------- More: six doors ---------- */
function actHub(){pg("Activities","moreTab()",grp("",[li("＋","New activity","","","cuList()"),li("↺","Saved settings","","","defSheet()")]))}
function setHub(){var d=dp();pg("Settings","moreTab()",grp("",[li("⚙️","Preferences","","","settingsPage()"),li("🌐","Language","","","langPage()"),li("🚪","Widgets and Siri","","","doorsPage()"),li("📱","Devices","","","devicesPage()"),li("♥","About and support",d.sup?"Supporter":"","","aboutPage()")]))}
moreTab=function(){stop();run=null;mpUpd();var d=dp();PAGE="more";tbar("more");
 $('<div class="cm"><div class="cph"><h1 class="lt">More'+(d.sup?' <span class="badge" title="Supporter">♥</span>':"")+'</h1></div><form class="find" onsubmit="findGo(event)" role="search"><input id="fq" type="search" placeholder="Find" aria-label="Find" autocomplete="off"></form>'+
 grp("",[li("🏃","Activities","","","actHub()"),li("📚","Library","","","libPage()"),li("🎓","Coach","","","coachPage()"),li("🎚","Sound","","","playbackPage()"),li("🗂","Data","","","dataPage()"),li("⚙️","Settings","","","setHub()")])+'<div style="height:30px"></div></div>')};
/* Library gains the connect rows so More stays short */
var _libPageC=libPage;libPage=function(){_libPageC();var l=document.querySelectorAll("#app .list");if(l.length)l[l.length-1].insertAdjacentHTML("beforeend",li("🔗","Connect","","","sourcesPage()"))};
/* shorter lead-ins on the second level */
(function(){var rep=[[/<p class="note" style="margin:0 16px 8px">Ponumika talks only[^<]*<\/p>/,'<p class="note" style="margin:0 16px 8px">Nothing is connected unless you connect it.</p>'],
 [/<p class="note" style="margin:0 16px 8px">Optional checks you can repeat[^<]*<\/p>/,'']];
 var _sp=sourcesPage;sourcesPage=function(){_sp();var n=document.querySelector("#app .note");if(n)n.textContent="Nothing is connected unless you connect it."};
 var _tp=testsPage;testsPage=function(b){_tp(b);var n=document.querySelector("#app .note");if(n)n.remove()};
 var _lp=langPage;langPage=function(){_lp();var n=document.querySelector("#app .note");if(n)n.textContent="Hebrew and Persian mirror the layout."};
 var _dp=doorsPage;doorsPage=function(){_dp();var n=document.querySelector("#app .note");if(n)n.remove()}})();
/* ===================== second pass: Strength, Yoga, Boxing, Calendar, Progress ===================== */
/* ---- Strength run: figure, one exercise, weight and reps, Log set ---- */
function strCalm(){var a=$id("app");if(!a)return;document.body.dataset.sr="1";var g=ART.str||["#2a6f6f","#10303a"];document.documentElement.style.setProperty("--rv1",g[0]);document.documentElement.style.setProperty("--rv2",g[1]);
 var lp=$id("lp");if(lp&&!lp.closest("details")){var lab=lp.closest("label");if(lab){var d=document.createElement("details");d.className="dis effort";d.innerHTML='<summary><span>Effort</span></summary><div class="disb"></div>';lab.parentNode.insertBefore(d,lab);d.querySelector(".disb").appendChild(lab)}}
 var h=null;a.querySelectorAll("h3.gh").forEach(function(x){if(/^Up next$/i.test(x.textContent))h=x});
 if(h){var l=h.nextElementSibling;if(l&&l.classList.contains("list")){var li=l.children;for(var i=li.length-2;i>=1;i--)li[i].remove();var last=l.lastElementChild;if(last&&li.length>1){}h.remove()}}
 var r=$id("rest");if(r)r.style.display=(run&&run.rest>0)?"":"none"}
var _rsC=renderStr;renderStr=function(){_rsC.apply(this,arguments);strCalm()};
var _usC=updStr;updStr=function(){_usC.apply(this,arguments);var r=$id("rest");if(r&&run)r.style.display=run.rest>0?"":"none"};
var _rmC=runMoreSheet;runMoreSheet=function(){_rmC();var l=document.querySelector("#sheet .shp .list");if(l)l.insertAdjacentHTML("afterbegin",li("⚙︎","Settings","","","actSet()"))};
var _bkC=backRun;backRun=function(){document.body.dataset.sr="";return _bkC.apply(this,arguments)};
/* ---- Calendar: the month, the day, one plus ---- */
var _calC=calTab;calTab=function(){_calC();var a=$id("app");if(!a)return;
 var tail=a.lastElementChild;if(tail&&tail.classList.contains("list")&&/New activity/.test(tail.textContent))tail.remove();else a.querySelectorAll(".list").forEach(function(x){if(/My activities/.test(x.textContent))x.remove()});
 var sc=a.querySelector(".cah2 .tx");if(sc){sc.className="cmplus";sc.setAttribute("aria-label","Schedule");sc.textContent="＋"}
 var n=a.querySelector("p.note");if(n&&/Nothing scheduled/.test(n.textContent)){var f=document.createElement("div");f.className="cmempty";f.innerHTML='<span class="cmfig" aria-hidden="true" style="background:linear-gradient(160deg,'+(ART.yoga||["#2a6f6f"])[0]+','+(ART.yoga||["","#10303a"])[1]+')">'+tileFig("yoga")+'</span><span>Nothing planned</span>';n.replaceWith(f)}};
/* ---- Progress: one number, a row per activity ---- */
function pth(id){var g=ART[id]||["#2a6f6f","#10303a"];return'<span class="pth" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')" aria-hidden="true">'+tileFig(id)+'</span>'}
function prRow(t,sub,val,fn,id){return'<button class="li prr" onclick="'+fn+'">'+(id?pth(id):'')+'<span class="ltx"><span class="lt">'+t+'</span>'+(sub?'<small>'+sub+'</small>':'')+'</span><span class="lv">'+(val||"")+'</span><span class="chv" aria-hidden="true">›</span></button>'}
prog=function(){stop();run=null;mpUpd();PAGE="prog";tbar("prog");var per=PG.per,m={},tr=0,AB=allBadges(),earned=AB.filter(function(b){return b.e}).length;
 S.hist.forEach(function(h){if(!inPer(h,per))return;var id=hid(h);m[id]=(m[id]||0)+h.min;tr+=h.min});
 var ids=Object.keys(m).filter(function(i){return aOf(i)}).sort(function(a,b){return m[b]-m[a]}),acc=0,st=ids.map(function(id){var i=A.indexOf(aOf(id)),a0=acc/tr*100;acc+=m[id];return PC[(i<0?13:i)%PC.length]+" "+a0.toFixed(2)+"% "+(acc/tr*100).toFixed(2)+"%"}).join(","),
 ring=tr?'conic-gradient('+st+')':'var(--line)';
 $('<div class="cm"><div class="cph"><h1 class="lt">Progress</h1></div>'+seg([["today","Today"],["week","Week"],["all","All"]],per,"setPer")+
 '<div class="prh"><div class="pie" role="img" aria-label="Time by activity" style="background:'+ring+'"><span>'+(tr?dm(tr):"0")+'</span></div></div>'+
 (ids.length?'<div class="list">'+ids.map(function(id){return prRow(esc(aOf(id).n),"",dm(m[id]),"progAct('"+id+"')",id)}).join("")+'</div>':'<div class="cmempty"><span>Nothing yet</span></div>')+
 '<div class="list" style="margin-top:16px">'+prRow("Awards","",earned+" of "+AB.length,"awardsSheet()")+prRow("Tests","","","testsPage('prog()')")+prRow("Listening","","","listenPage('prog()')")+prRow("Data","",S.hist.length+"","dataSheet()")+'</div><div style="height:30px"></div></div>')};
var _paC=progAct;progAct=function(id){_paC(id);var a=$id("app"),ac=aOf(id),s=aStats(id),now=Date.now(),g=ART[id]||["#2a6f6f","#10303a"],days=[],dl=[],mx=1;
 for(var i=6;i>=0;i--){var d0=dayStart(now)-i*DAY,v=sum(s.L.filter(function(h){return h.d>=d0&&h.d<d0+DAY}),function(h){return h.min});days.push(v);mx=Math.max(mx,v);dl.push(new Date(d0).toLocaleDateString(undefined,{weekday:"narrow"}))}
 var nav=a.querySelector(".nav"),rest=[];var x=nav&&nav.nextElementSibling;while(x){rest.push(x);x=x.nextElementSibling}
 var box=document.createElement("details");box.className="dis cmmore";box.innerHTML='<summary><span>More</span></summary><div class="disb"></div>';rest.forEach(function(n){box.querySelector(".disb").appendChild(n)});
 var top=document.createElement("div");top.className="cm";top.innerHTML='<div class="cmsum" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')">'+cmFig(id)+'<h1 class="lt">'+esc(ac.n)+'</h1></div>'+
  '<div class="pnum"><div><b>'+dm(s.wm)+'</b><small>This week</small></div><div><b>'+dm(s.min)+'</b><small>All time</small></div></div><div class="spark7" role="img" aria-label="Last 7 days">'+days.map(function(v,i){return'<div><i style="height:'+Math.max(4,Math.round(v/mx*64))+'px"></i><small>'+dl[i]+'</small></div>'}).join("")+'</div>';
 top.appendChild(box);nav.insertAdjacentElement("afterend",top)};
/* ===================== third pass: the remaining pages ===================== */
/* ---- Drive (voice only): same figure, time, Pause ---- */
var _viewV=view;view=function(){_viewV();var v=document.querySelector("#app .voice");if(!v){if(document.body.dataset.rv=="v")document.body.dataset.rv="";return}
 document.body.dataset.rv="v";var g=ART[cur.id]||["#2a6f6f","#10303a"];document.documentElement.style.setProperty("--rv1",g[0]);document.documentElement.style.setProperty("--rv2",g[1]);
 var pz=$id("pz");if(pz)pz.className="cmpz";var e=v.querySelector("button[onclick='done()']");if(e){e.className="cmend";e.textContent="End"}
 v.querySelectorAll("small,p").forEach(function(x){if(/Eyes on the road|voice only/.test(x.textContent))x.remove()})};
/* ---- About: a figure, the name, four rows ---- */
var _aboutC=aboutPage;aboutPage=function(){_aboutC();var a=$id("app"),nav=a.querySelector(".nav");if(!nav)return;var sup=dp().sup;
 var cards=[],h=null;a.querySelectorAll("h3.gh").forEach(function(x){cards.push([x.textContent,x.nextElementSibling])});
 var get=function(t){var r=cards.filter(function(c){return c[0]==t})[0];return r?r[1].outerHTML:""};
 var g=ART.yoga||["#2a6f6f","#10303a"];
 var body='<div class="cm"><div class="cmsum" style="background:linear-gradient(160deg,'+g[0]+','+g[1]+')">'+cmFig("yoga")+'<h1 class="lt">Ponumika</h1><p>by Parso</p></div>'+
  grp("",[li("♥","Supporter badge",sup?"Thank you":"","","supSheet()"),li("🔒","Principles","","","abSheet('Principles')"),li("📚","Evidence and credits","","","abSheet('Credits')"),li("⚕︎","Please note","","","abSheet('Please note')")])+'</div>';
 window.AB_HTML={Principles:get("Principles"),Credits:get("Credits")+get("Evidence behind the tips")+get("Music and sound credits"),"Please note":get("Please note")};
 nav.insertAdjacentHTML("afterend",body);var x=nav.nextElementSibling.nextElementSibling;while(x){var n=x.nextElementSibling;x.remove();x=n}var h=a.querySelector("h1.lt:not(.cmsum h1)");if(h&&!h.closest(".cm"))h.remove()};
function abSheet(k){sheet(shHead(k)+(AB_HTML[k]||""))}
/* ---- Awards: a figure and a row of dots per activity ---- */
awardsSheet=function(){var AB=allBadges(),ge=globalBadges(),dots=function(L){return'<span class="dots">'+L.map(function(b){return'<i class="'+(b.e?"on":"")+'" title="'+esc(b.l)+'"></i>'}).join("")+'</span>'};
 sheet(shHead("Awards")+'<div class="list">'+(ge.length?'<div class="li" style="cursor:default"><span class="pth" style="background:linear-gradient(160deg,#ffc247,#f07e3a)"></span><span class="ltx"><span class="lt">Overall</span></span>'+dots(ge)+'</div>':"")+
  A.map(function(a){var L=ladder(a.id);return L.length?'<div class="li" style="cursor:default">'+pth(a.id)+'<span class="ltx"><span class="lt">'+esc(a.n)+'</span></span>'+dots(L)+'</div>':""}).join("")+'</div>',awardsSheet)};
/* ---- Audio: choose, then play ---- */
var _audC=audSheet;audSheet=function(){_audC();var p=document.querySelector("#sheet .shp");if(!p)return;var info=[];
 p.querySelectorAll(":scope>small.gf,:scope>.card,:scope>p.note").forEach(function(x){if(/Music matched|bundled|No pick|No sound/.test(x.textContent))info.push(x)});
 if(info.length){var d=document.createElement("details");d.className="dis";d.innerHTML='<summary><span>About this</span></summary><div class="disb"></div>';info.forEach(function(x){d.querySelector(".disb").appendChild(x)});p.appendChild(d)}};
/* ---- empty states get the figure ---- */
function emptyFig(t,id){return'<div class="cmempty"><span class="cmfig" aria-hidden="true" style="background:linear-gradient(160deg,'+(ART[id]||["#2a6f6f"])[0]+','+(ART[id]||["","#10303a"])[1]+')">'+tileFig(id)+'</span><span>'+t+'</span></div>'}
var _cuC=cuList;cuList=function(){_cuC();document.querySelectorAll("#sheet .note").forEach(function(n){if(/None yet/.test(n.textContent))n.outerHTML=emptyFig("Nothing yet","yoga")})};
var _dfC=defSheet;defSheet=function(){_dfC();document.querySelectorAll("#sheet .shp > p, #sheet .shp > small").forEach(function(n){if(/Activities that skip setup|None yet/.test(n.textContent))n.remove()});var q=document.querySelector("#sheet .shp");if(q&&/None yet/.test(q.textContent)){q.querySelectorAll("p,small,.note").forEach(function(n){if(/None yet|first time you start/.test(n.textContent))n.outerHTML=emptyFig("Nothing saved","walk")})}};
