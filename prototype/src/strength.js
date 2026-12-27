/* ===== Ponumika V5 · strength: planner, suggestions, live editing ===== */
var GOALS={str:{n:"Strength",sets:4,reps:[3,6],iso:[6,10],rest:150},hyp:{n:"Muscle",sets:3,reps:[8,12],iso:[10,15],rest:90},end:{n:"Endurance",sets:2,reps:[12,20],iso:[15,20],rest:60}};
var SLOTS=[["squat","lunge","leg_press","step_up"],["conventional_deadlift","hip_hinge","hip_extension"],["horizontal_press","incline_press"],["horizontal_pull","vertical_pull"],["vertical_press"],["vertical_pull","horizontal_pull"],["elbow_flexion"],["elbow_extension","horizontal_press_triceps_bias"],["shoulder_abduction","reverse_fly","face_pull"],["anti_extension","trunk_flexion"],["plantar_flexion_straight_knee"],["knee_flexion","knee_extension"]];
var MG=[["Chest",["chest"]],["Back",["lats","middle_back"]],["Shoulders",["shoulders"]],["Biceps",["biceps"]],["Triceps",["triceps"]],["Quads",["quadriceps"]],["Hamstrings",["hamstrings"]],["Glutes",["glutes"]],["Calves",["calves"]],["Abs",["abdominals"]]];
var SEED=0,swEq=true,addQ="",addCat="strength",addDone={};
var CIT_URL="https://github.com/johnarleyburns/parso-workout-ios-app/blob/main/docs/CITATIONS.md",REG_URL="https://github.com/johnarleyburns/parso-workout-ios-app/blob/main/CadenceCore/Sources/CadenceCore/Citation.swift",METH_URL="https://github.com/johnarleyburns/free-exercise-db-plusplus/blob/main/docs/METHODOLOGY.md",SCH_URL="https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7927075/";
function hash(s){var h=0;for(var i=0;i<s.length;i++)h=(h*31+s.charCodeAt(i))|0;return Math.abs(h)}
function eqName(k){var m=EQL.find(function(x){return x[0]==k});return(m?m[1]:k||"Body only").toLowerCase()}
function isStretch(id){var e=X(id);return !!e&&e.cat=="stretching"}
function repsTxt(it){if(it.rs)return it.rs.join("/");var r=it.reps||[10,10];return r[0]==r[1]?""+r[0]:r[0]+"–"+r[1]}
function rxTxt(it){return it.sets+" × "+repsTxt(it)+(it.u=="s"?" s":"")}
function thumb(id){return'<div class="thumb" style="background-image:url(img/'+esc(id)+'.jpg)" role="img" aria-label="'+esc(X(id).n)+'"></div>'}
function anim(id){return'<div class="anim" role="img" aria-label="Start and end positions: '+esc(X(id).n)+'" style="background-image:url(img/'+esc(id)+'.jpg)"></div>'}
function mkItem(id,goal){var e=X(id),g=GOALS[goal||PL.goal];
 if(e.cat=="stretching")return{id:id,sets:1,reps:[30,30],u:"s",rest:10,done:[]};
 var c=e.mc=="compound";return{id:id,sets:c?g.sets:Math.max(2,g.sets-1),reps:(c?g.reps:g.iso).slice(),rest:c?g.rest:Math.max(45,g.rest-30),done:[]}}
function okEx(e){return["strength","powerlifting","plyometrics"].indexOf(e.cat)>=0&&e.lv!="expert"&&S.eq.indexOf(e.eq)>=0}
function sgScore(e){return(e.mc=="compound"?3:0)+(e.cf=="high"?1:0)+hash(e.id+":"+SEED)%100/50}
function suggestPlan(goal,mins){var g=GOALS[goal],n=Math.max(2,Math.min(8,Math.floor(mins/(g.sets*2.2+1)))),used={},pats={},items=[];
 for(var round=0;round<2&&items.length<n;round++){
  for(var si=0;si<SLOTS.length&&items.length<n;si++){
   var c=DBL.filter(function(e){var p=e.pt[0]||"";return okEx(e)&&!used[e.id]&&!pats[p]&&SLOTS[si].indexOf(p)>=0});
   if(!c.length)continue;c.sort(function(a,b){return sgScore(b)-sgScore(a)});
   used[c[0].id]=1;pats[c[0].pt[0]]=1;items.push(mkItem(c[0].id,goal))}
  pats={}}
 return items}
function estMin(items){return Math.max(1,Math.round(items.reduce(function(a,it){return a+it.sets*(it.u=="s"?(it.reps[0]+it.rest)/60:(40+it.rest)/60)+.5},0)))}
function cov(items){var m={};items.forEach(function(it){var e=X(it.id);if(!e||e.cat=="stretching")return;e.d.forEach(function(k){m[k]=(m[k]||0)+it.sets});e.i.forEach(function(k){m[k]=(m[k]||0)+it.sets*.5})});
 return MG.map(function(g){return[g[0],Math.max.apply(null,g[1].map(function(k){return m[k]||0}))]})}
var UI={hr:0,cv:0,cvm:"map",cvi:[]};
function covList(items){var c=cov(items);return c.map(function(x){var p=Math.min(100,x[1]/6*100);return'<div style="margin:6px 0"><div class="bar"><span>'+x[0]+'</span><b>'+(Math.round(x[1]*10)/10)+'</b></div><div class="pb"><i style="width:'+p+'%"></i></div></div>'}).join("")+'<small>Effective sets: DB++ credit direct 1.0, indirect 0.5, stabilizer 0. '+lnk(METH_URL,"How DB++ assigns muscle roles")+'</small>'}
function covMap(items){var r={},pn={},sn={};items.forEach(function(it){var e=X(it.id);if(!e||e.cat=="stretching")return;e.i.forEach(function(k){if(!r[k])r[k]="s";sn[k]=1});e.d.forEach(function(k){r[k]="p";pn[k]=1});});Object.keys(pn).forEach(function(k){delete sn[k]});
 return mmapR(r,Object.keys(pn).map(mname).join(", ")||"none",Object.keys(sn).map(mname).join(", ")||"none","Whole list: primary","secondary")}
function covBody(items){return'<div class="row" style="margin:8px 0"><button class="'+(UI.cvm=="map"?"on":"")+'" onclick="setCv(\'map\')">Map</button><button class="'+(UI.cvm=="list"?"on":"")+'" onclick="setCv(\'list\')">List</button></div>'+(UI.cvm=="map"?covMap(items):covList(items))}
function setCv(m){UI.cvm=m;UI.cv=1;document.querySelectorAll(".cvb").forEach(function(el){el.innerHTML=covBody(UI.cvi)})}
function covHtml(items){UI.cvi=items;return'<details class="card" ontoggle="UI.cv=this.open?1:0"'+(UI.cv?" open":"")+'><summary><b>Muscle coverage</b> <small>· whole workout</small></summary><div class="cvb">'+covBody(items)+'</div></details>'}
function altList(idx){var it=PL.items[idx],e0=X(it.id),inPl={};PL.items.forEach(function(x){inPl[x.id]=1});
 return DBL.filter(function(e){return e.id!=e0.id&&!inPl[e.id]&&(e0.cat=="stretching")==(e.cat=="stretching")&&e.lv!="expert"&&(!swEq||S.eq.indexOf(e.eq)>=0)}).map(function(e){
  var same=e.pt[0]&&e.pt[0]==e0.pt[0],sp=same?4:(e.pt.some(function(p){return e0.pt.indexOf(p)>=0})?2:0),inter=e.d.filter(function(m){return e0.d.indexOf(m)>=0}).length,uni=new Set(e.d.concat(e0.d)).size||1;
  var sc=sp+3*inter/uni+(S.eq.indexOf(e.eq)>=0?1:-3)+(e.eq!=e0.eq?.3:0)+hash(e.id+SEED)%10/100;
  return{e:e,ok:sp>0||inter>0,sc:sc,why:(same?"Same movement ("+mname(e.pt[0])+")":"Similar muscles")+" · "+e.d.slice(0,2).map(mname).join(", ")+" · "+eqName(e.eq)+(e.eq!=e0.eq?" instead of "+eqName(e0.eq):"")}
 }).filter(function(x){return x.ok}).sort(function(a,b){return b.sc-a.sc}).slice(0,8)}
function sugList(){var items=PL.items,c=cov(items),inPl={};items.forEach(function(x){inPl[x.id]=1});
 var cm={};c.forEach(function(x){cm[x[0]]=x[1]});
 return DBL.filter(function(e){return okEx(e)&&!inPl[e.id]}).map(function(e){var gain=0,why=[];
  MG.forEach(function(g){var cr=0;g[1].forEach(function(k){cr=Math.max(cr,e.d.indexOf(k)>=0?1:(e.i.indexOf(k)>=0?.5:0))});var def=Math.max(0,6-cm[g[0]])/6;if(cr>0&&def>0){gain+=def*cr;if(def>=.5&&cr>=1)why.push(g[0]+" ("+(Math.round(cm[g[0]]*10)/10)+" sets so far)")}});
  gain+=(e.mc=="compound"?.3:0)+hash(e.id+":"+SEED)%100/1000;
  return{e:e,sc:gain,why:why.length?"Adds "+why.slice(0,3).join(", "):"Rounds out the session"}}).filter(function(x){return x.sc>.4}).sort(function(a,b){return b.sc-a.sc}).slice(0,6)}
/* ----- plan edits (work in planning and mid-workout) ----- */
function plChanged(){if(run&&cur&&cur.id=="str"){renderStr();mpUpd()}else if(cur&&cur.id=="str"&&!run){draw()}refreshSheet()}
function plAdd(id){var it=mkItem(id);if(run&&cur.id=="str")PL.items.splice(run.ci+1,0,it);else PL.items.push(it);addDone[id]=1;plChanged()}
function plRemove(i){PL.items.splice(i,1);if(run){if(i<run.ci)run.ci--;if(run.ci>=PL.items.length)run.ci=Math.max(0,PL.items.length-1)}plChanged()}
function plMove(i,d){var j=i+d;if(j<0||j>=PL.items.length)return;var t=PL.items[i];PL.items[i]=PL.items[j];PL.items[j]=t;if(run){if(run.ci==i)run.ci=j;else if(run.ci==j)run.ci=i}plChanged()}
function plSwap(i,id){var it=PL.items[i],n=mkItem(id),d=it.done?it.done.length:0;
 if(run&&d>0&&d<it.sets){n.sets=it.sets-d;n.reps=it.reps.slice();it.sets=d;PL.items.splice(i+1,0,n);if(run.ci==i)run.ci=i+1}else{n.sets=it.sets;n.reps=it.reps.slice();n.rest=it.rest;PL.items[i]=n}
 closeSheet();plChanged();if(run)exIntro(run.ci)}
function plRx(i,k,d){var it=PL.items[i];if(!it)return;
 if(k=="sets")it.sets=Math.max((it.done&&it.done.length)||1,Math.min(10,it.sets+d));
 else if(k=="reps"){var st=it.u=="s"?5:1;it.reps=[Math.max(1,it.reps[0]+d*st),Math.max(1,it.reps[1]+d*st)];delete it.rs}
 else if(k=="rest")it.rest=Math.max(0,Math.min(300,it.rest+d*15));
 plChanged()}
function loadProg(pi,si){var p=PROG[pi],s=p.sessions[si];PL.items=s.items.filter(function(x){return X(x.id)}).map(function(x){var e=X(x.id);return{id:x.id,sets:x.sets,reps:x.reps?x.reps.slice():[x.rs[0],x.rs[0]],rs:x.rs?x.rs.slice():undefined,note:x.note,rest:e.mc=="compound"?120:75,u:e.cat=="stretching"?"s":undefined,done:[]}});
 PL.src="Program: "+p.n+" · "+s.n;closeSheet();draw()}
/* ----- sheets ----- */
var SH=null;
function sheet(html,refresh){SH=refresh||null;var el=document.getElementById("sheet");el.innerHTML='<div class="shb" onclick="closeSheet()"></div><div class="shp" role="dialog" aria-modal="true" tabindex="-1">'+html+'</div>';el.style.display="block";try{el.querySelector(".shp").focus()}catch(e){}}
function closeSheet(){var el=document.getElementById("sheet");el.style.display="none";el.innerHTML="";SH=null}
function refreshSheet(){if(SH)SH()}
function shHead(t,back){return'<div class="bar" style="margin-bottom:8px">'+(back?'<button onclick="'+back+'">‹ Back</button>':'<b>'+esc(t)+'</b>')+(back?'<b>'+esc(t)+'</b>':'')+'<button onclick="closeSheet()" aria-label="Close">✕</button></div>'}
function stepper(lbl,val,fnm,i,k){return'<div class="bar" style="margin:6px 0"><span>'+lbl+'</span><span><button aria-label="Less '+lbl+'" onclick="'+fnm+'('+i+',\''+k+'\',-1)">−</button> <b style="display:inline-block;min-width:64px;text-align:center">'+val+'</b> <button aria-label="More '+lbl+'" onclick="'+fnm+'('+i+',\''+k+'\',1)">+</button></span></div>'}
function infoHtml(id){var e=X(id),p=e.pt[0],ev=EVD.patterns&&EVD.patterns[p];
 var chips=function(a,c,l){return a.length?'<div style="margin:6px 0"><small>'+l+'</small><div class="row">'+a.map(function(m){return'<span class="chip '+c+'">'+mname(m)+'</span>'}).join("")+'</div></div>':""};
 return anim(id)+mmap(id)+'<h1 style="font-size:22px">'+esc(e.n)+'</h1><small>'+eqName(e.eq)+' · '+(e.lv||"")+' · '+(e.mc||e.cat)+'</small>'+
 chips(e.d,"c1","Direct muscles · credit 1.0")+chips(e.i,"c2","Indirect · credit 0.5")+chips(e.s,"c3","Stabilizers · credit 0")+
 '<h2>How to</h2><ol style="padding-left:20px;margin:0">'+e.ins.map(function(t){return'<li style="margin:6px 0;line-height:1.45">'+esc(t)+'</li>'}).join("")+'</ol>'+
 '<h2>Evidence</h2>'+(ev?'<div class="card"><small>Movement pattern: '+mname(p)+' · '+esc(ev.st)+'</small><p style="margin:6px 0">'+esc(ev.sum)+'</p>'+ev.refs.map(function(r){return'<div style="margin:4px 0">'+lnk(r.u,r.t)+'</div>'}).join("")+'</div>':'<div class="card"><small>No pattern evidence recorded for this exercise.</small></div>')+
 '<small>Exercise text and photos: Free Exercise DB (public domain) as annotated in '+lnk("https://github.com/johnarleyburns/free-exercise-db-plusplus","Free Exercise DB++")+'. Muscle roles are an analytics model, not a medical diagnostic.</small>'}
function peek(id,back){sheet(shHead(X(id).n,back)+infoHtml(id),function(){})}
function exSheet(i){var it=PL.items[i];if(!it)return closeSheet();var inS=!!run;
 sheet(shHead("Exercise")+infoHtml(it.id)+'<h2>Prescription</h2><div class="card">'+stepper("Sets",it.sets,"plRx",i,"sets")+stepper(it.u=="s"?"Seconds":"Reps",repsTxt(it),"plRx",i,"reps")+stepper("Rest",it.rest+" s","plRx",i,"rest")+(it.note?'<small>'+esc(it.note)+'</small>':'')+'</div>'+
 '<div class="row"><button onclick="swapSheet('+i+')">⇄ Swap</button><button onclick="plMove('+i+',-1)" aria-label="Move earlier">↑</button><button onclick="plMove('+i+',1)" aria-label="Move later">↓</button><button onclick="plRemove('+i+');closeSheet()" aria-label="Remove">🗑</button></div>'+(inS?'<button class="pri" onclick="goIdx('+i+');closeSheet()">Go to this exercise</button>':''),function(){if(PL.items[i])exSheet(i)})}
function swapSheet(i){var it=PL.items[i],L=altList(i);
 sheet(shHead("Swap "+X(it.id).n,"exSheet("+i+")")+'<div class="row" style="margin:8px 0"><button class="'+(swEq?"on":"")+'" onclick="swEq=true;swapSheet('+i+')">Equipment I have</button><button class="'+(!swEq?"on":"")+'" onclick="swEq=false;swapSheet('+i+')">Any equipment</button></div>'+
 (it.done&&it.done.length&&run?'<small>'+it.done.length+' set(s) already logged stay under '+esc(X(it.id).n)+'; the swap covers the rest.</small>':'')+
 (L.length?L.map(function(x){return'<div class="fit" style="gap:10px;align-items:center"><div style="display:flex;gap:10px;align-items:center;flex:1;cursor:pointer" onclick="plSwap('+i+',\''+x.e.id+'\')">'+thumb(x.e.id)+'<span><b>'+esc(x.e.n)+'</b><br><small>'+esc(x.why)+'</small></span></div><button aria-label="Info" onclick="peek(\''+x.e.id+'\',\'swapSheet('+i+')\')">ⓘ</button></div>'}).join(""):'<p>No close matches for that equipment. Try “Any equipment”.</p>'),function(){if(PL.items[i])swapSheet(i)})}
function addSheet(){var q=addQ.toLowerCase(),L=DBL.filter(function(e){return(addCat=="stretching")==(e.cat=="stretching")&&(!q||(e.n+" "+e.d.join(" ")+" "+e.eq).toLowerCase().indexOf(q)>=0)&&(addCat=="stretching"||S.eq.indexOf(e.eq)>=0||q)}).slice(0,30);
 sheet(shHead("Add exercise")+'<input id="adq" type="search" placeholder="Search name, muscle or equipment" value="'+esc(addQ)+'" oninput="addQ=this.value;addList()" aria-label="Search exercises"><div class="row" style="margin:8px 0"><button class="'+(addCat=="strength"?"on":"")+'" onclick="addCat=\'strength\';addSheet()">Exercises</button><button class="'+(addCat=="stretching"?"on":"")+'" onclick="addCat=\'stretching\';addSheet()">Stretches</button></div><small>'+(run?"New exercises go right after the current one.":"New exercises go to the end of the list.")+' Showing equipment you have unless you search.</small><div id="adl"></div>',function(){addList()});addList()}
function addList(){var q=addQ.toLowerCase(),L=DBL.filter(function(e){return(addCat=="stretching")==(e.cat=="stretching")&&(!q||(e.n+" "+e.d.join(" ")+" "+e.eq).toLowerCase().indexOf(q)>=0)&&(addCat=="stretching"||S.eq.indexOf(e.eq)>=0||q)}).slice(0,30),el=document.getElementById("adl");if(!el)return;
 el.innerHTML=L.length?L.map(function(e){var inL=PL.items.some(function(x){return x.id==e.id});return'<div class="fit" style="gap:10px;align-items:center"><div style="display:flex;gap:10px;align-items:center;flex:1;cursor:pointer" onclick="plAdd(\''+e.id+'\')">'+thumb(e.id)+'<span><b>'+esc(e.n)+'</b>'+(inL?' ✓':'')+'<br><small>'+e.d.slice(0,2).map(mname).join(", ")+' · '+eqName(e.eq)+'</small></span></div><button aria-label="Info" onclick="peek(\''+e.id+'\',\'addSheet()\')">ⓘ</button></div>'}).join(""):'<p>No matches.</p>'}
function sugSheet(){var L=sugList();SEED+=0;
 sheet(shHead("Suggest")+covHtml(PL.items)+'<h2>Fills the gaps</h2>'+(L.length?L.map(function(x){return'<div class="fit" style="gap:10px;align-items:center"><div style="display:flex;gap:10px;align-items:center;flex:1;cursor:pointer" onclick="plAdd(\''+x.e.id+'\')">'+thumb(x.e.id)+'<span><b>'+esc(x.e.n)+'</b><br><small>'+esc(x.why)+' · '+eqName(x.e.eq)+'</small></span></div><button aria-label="Info" onclick="peek(\''+x.e.id+'\',\'sugSheet()\')">ⓘ</button></div>'}).join(""):'<p>Coverage looks balanced for this session.</p>')+'<button style="width:100%;margin-top:10px" onclick="SEED++;sugSheet()">Show different options</button>',function(){sugSheet()})}
function listSheet(){var h=PL.items.map(function(it,i){return'<div class="fit" style="gap:8px;align-items:center">'+thumb(it.id)+'<span style="flex:1;cursor:pointer" onclick="exSheet('+i+')"><b>'+esc(X(it.id).n)+'</b>'+(run&&i==run.ci?' ◀':'')+'<br><small>'+rxTxt(it)+(it.done&&it.done.length?' · '+it.done.length+' done':'')+'</small></span><button aria-label="Earlier" onclick="plMove('+i+',-1)">↑</button><button aria-label="Later" onclick="plMove('+i+',1)">↓</button><button aria-label="Remove" onclick="plRemove('+i+')">✕</button></div>'}).join("");
 sheet(shHead("Edit list")+(h||'<p>No exercises yet.</p>')+'<button style="width:100%;margin-top:10px" onclick="addSheet()">＋ Add exercise</button>',function(){listSheet()})}
function progSheet(){sheet(shHead("Popular programs")+'<small>Templates are stored as DB++ PLAN files. Each shows whether research backs it.</small>'+PROG.map(function(p,i){return'<div class="card" style="cursor:pointer" onclick="progPick('+i+')"><b>'+esc(p.n)+'</b> <small>· '+p.lv+' · '+p.dpw+' days/week · '+p.goal+'</small><p style="margin:6px 0">'+esc(p.d)+'</p><small>'+esc(p.note)+'</small></div>'}).join(""),function(){})}
function progPick(i){var p=PROG[i];if(p.sessions.length==1)return loadProg(i,0);
 sheet(shHead(p.n,"progSheet()")+'<small>Pick a session. '+esc(p.note)+'</small>'+p.sessions.map(function(s,j){return'<div class="card" style="cursor:pointer" onclick="loadProg('+i+','+j+')"><b>'+esc(s.n)+'</b><br><small>'+s.items.map(function(x){return esc(X(x.id).n)}).join(" · ")+'</small></div>'}).join(""),function(){})}
/* ----- strength setup panel ----- */
function strPanel(){var g=GOALS[PL.goal],E=EQL.filter(function(x){return DBL.some(function(e){return e.eq==x[0]})});
 if(DATA!="ok")return'<div class="card">Exercise data could not load, so strength planning is unavailable. Other activities still work.</div>';
 return'<h2>Workout</h2><div class="row"><button onclick="doSuggest()">✨ Suggest</button><button onclick="progSheet()">📋 Programs</button><button '+(S.lp?'':'disabled ')+'onclick="repeatLast()">↻ Last</button></div>'+
 '<div class="row" style="margin:8px 0">'+Object.keys(GOALS).map(function(k){return'<button class="'+(PL.goal==k?"on":"")+'" onclick="PL.goal=\''+k+'\';draw()">'+GOALS[k].n+'</button>'}).join("")+'</div>'+
 '<small>Rep ranges are broadly consistent with '+lnk(SCH_URL,"Schoenfeld et al. (2021)")+' (heavier for strength, lighter for endurance).</small>'+
 '<h2>Equipment</h2><div class="row" style="gap:6px">'+E.map(function(x){var on=S.eq.indexOf(x[0])>=0;return'<button class="'+(on?"on":"")+'" aria-pressed="'+on+'" onclick="togEq(\''+x[0]+'\')" style="flex:none;padding:8px 10px">'+x[1]+'</button>'}).join("")+'</div>'+
 '<h2>Your list'+(PL.src?' <small style="text-transform:none;letter-spacing:0">· '+esc(PL.src)+'</small>':'')+'</h2>'+
 (PL.items.length?PL.items.map(function(it,i){var e=X(it.id);return'<div class="card" style="display:flex;gap:10px;align-items:center;cursor:pointer" onclick="exSheet('+i+')">'+thumb(it.id)+'<span style="flex:1"><b>'+esc(e.n)+'</b><br><small>'+rxTxt(it)+' · '+e.d.slice(0,2).map(mname).join(", ")+'</small></span><span>›</span></div>'}).join("")+'<div class="row"><button onclick="addSheet()">＋ Add</button><button onclick="listSheet()">✎ Edit list</button><button onclick="sugSheet()">✨ Gaps</button></div><p><small>About '+estMin(PL.items)+' min · tap an exercise for photos, steps, muscles and evidence.</small></p>'+covHtml(PL.items):
  '<div class="card"><p style="margin:0">No exercises yet. Tap Suggest, pick a program, or add your own.</p></div><div class="row"><button onclick="addSheet()">＋ Add exercise</button></div>')+
 '<p class="note">Coaching evidence: '+lnk(CIT_URL,"73 cited papers")+' · '+lnk(REG_URL,"citation registry")+' · '+lnk(METH_URL,"DB++ methodology")+'</p>'}
function togEq(k){var i=S.eq.indexOf(k);if(i>=0)S.eq.splice(i,1);else S.eq.push(k);save();draw()}
function doSuggest(){SEED++;PL.items=suggestPlan(PL.goal,sel.min||30);PL.src="Suggested · "+GOALS[PL.goal].n+" · "+(sel.min||30)+" min";if(!PL.items.length)PL.src="";draw()}
function repeatLast(){if(!S.lp)return;PL.items=S.lp.map(function(x){var o=JSON.parse(JSON.stringify(x));o.done=[];return o}).filter(function(x){return X(x.id)});PL.src="Last workout";draw()}
/* ----- live strength session ----- */
var ZN=[["Z1","Very light",.5,.6],["Z2","Light",.6,.7],["Z3","Moderate",.7,.8],["Z4","Hard",.8,.9],["Z5","Maximum",.9,1.01]];
function zoneOf(b){var p=b/S.hr.max,z=-1;for(var i=0;i<5;i++)if(p>=ZN[i][2])z=i;return z}
function firstTip(e){var t=(e.ins[0]||"").split(/(?<=[.!?])\s/)[0];return t&&t.length<=150?t:""}
function exIntro(i){var it=PL.items[i];if(!it)return;var e=X(it.id),t=firstTip(e);speak(e.n+". "+rxTxt(it).replace("×","sets of")+(t?". "+t:""),"tip")}
function goIdx(i){if(!run||i<0||i>=PL.items.length)return;run.ci=i;run.rest=0;run.in=null;renderStr();exIntro(i)}
function logSet(){var it=PL.items[run.ci];if(!it)return;var g=function(i){var e=document.getElementById(i);return e?parseFloat(e.value)||0:0},st=isStretch(it.id);
 var w=st?0:g("lw"),r=st?it.reps[0]:g("lr"),p=st?0:g("lp");it.done.push([w,r,p]);
 run.sets.push({id:it.id,n:it.done.length,w:w,r:r,p:p,t:Math.round(run.el),u:it.u||"",hr:Math.round(run.hr)});run.act=40;S.ls[it.id]=[w,r,p];run.in=null;
 if(it.done.length>=it.sets){var nx=nextIdx(run.ci);if(nx<0){run.rest=0;speak("Workout complete. Finish when you are ready.","cue")}else{run.ci=nx;startRest(it.rest);speak("Rest "+dur(it.rest)+". Next: "+X(PL.items[nx].id).n+".","cue")}}
 else{startRest(it.rest);speak("Rest "+dur(it.rest)+".","cue")}
 renderStr()}
function nextIdx(from){for(var k=1;k<=PL.items.length;k++){var j=(from+k)%PL.items.length,it=PL.items[j];if(it.done.length<it.sets)return j}return -1}
function startRest(s){run.rest=s;run.rt=s}
function adj(id,d){var e=document.getElementById(id);if(!e)return;e.value=Math.max(0,(parseFloat(e.value)||0)+d);run.in=[+document.getElementById("lw").value,+document.getElementById("lr").value,+document.getElementById("lp").value]}
function renderStr(){var it=PL.items[run.ci],e=it&&X(it.id),dn=PL.items.filter(function(x){return x.done.length>=x.sets}).length;
 var st=it&&isStretch(it.id),l=it&&(S.ls[it.id]||[0,it.reps[0],7]),iv=run.in||l,u=S.unit;
 var live=!it?'<div class="card">No exercises left. Add one below or finish.</div>':
 '<div class="card" style="padding:10px">'+anim(it.id)+mmap(it.id,"live")+'<div class="bar" style="margin-top:8px"><b style="font-size:20px">'+esc(e.n)+'</b><button onclick="exSheet('+run.ci+')" aria-label="Details">ⓘ</button></div>'+
 '<small>Exercise '+(run.ci+1)+' of '+PL.items.length+' · set '+Math.min(it.done.length+1,it.sets)+' of '+it.sets+' · '+repsTxt(it)+(st?' s':' reps')+'</small>'+(it.note?'<br><small>'+esc(it.note)+'</small>':'')+
 (st?'<button class="pri" style="margin-top:10px" onclick="logSet()">Done</button>':
 '<div class="row" style="margin:10px 0;gap:6px;flex-wrap:nowrap"><label style="flex:1"><small>Weight ('+u+')</small><div class="row" style="gap:4px;flex-wrap:nowrap"><button aria-label="Less weight" onclick="adj(\'lw\',-'+(u=="lb"?5:2.5)+')" style="padding:8px">−</button><input id="lw" type="number" inputmode="decimal" value="'+iv[0]+'" oninput="run.in=[+lw.value,+lr.value,+lp.value]" style="padding:8px"><button aria-label="More weight" onclick="adj(\'lw\','+(u=="lb"?5:2.5)+')" style="padding:8px">+</button></div></label><label style="flex:1"><small>Reps</small><div class="row" style="gap:4px;flex-wrap:nowrap"><button aria-label="Fewer reps" onclick="adj(\'lr\',-1)" style="padding:8px">−</button><input id="lr" type="number" inputmode="numeric" value="'+iv[1]+'" oninput="run.in=[+lw.value,+lr.value,+lp.value]" style="padding:8px"><button aria-label="More reps" onclick="adj(\'lr\',1)" style="padding:8px">+</button></div></label><label style="width:64px"><small>RPE</small><input id="lp" type="number" inputmode="decimal" min="1" max="10" value="'+iv[2]+'" oninput="run.in=[+lw.value,+lr.value,+lp.value]" style="padding:8px"></label></div><button class="pri" onclick="logSet()">Log set</button>')+
 (S.ls[it.id]?'<small>Last time: '+S.ls[it.id][0]+' '+u+' × '+S.ls[it.id][1]+' @ RPE '+S.ls[it.id][2]+'</small>':'')+'</div>';
 var up=PL.items.map(function(x,i){return'<div class="fit" style="gap:10px;align-items:center;cursor:pointer;'+(i==run.ci?'background:color-mix(in srgb,var(--acc) 12%,transparent)':'')+'" onclick="goIdx('+i+')">'+thumb(x.id)+'<span style="flex:1"><b>'+esc(X(x.id).n)+'</b><br><small>'+rxTxt(x)+'</small></span><b>'+(x.done.length>=x.sets?'✓':x.done.length+'/'+x.sets)+'</b></div>'}).join("");
 $('<div class="bar"><b>🏋️ Strength</b><small id="au"></small></div><div class="bar"><div class="big sm" id="tm" style="margin:0"></div><small>'+dn+' of '+PL.items.length+' exercises done</small></div><div class="pb"><i id="pg"></i></div>'+hrLive()+live+
 '<div class="card" id="rest" style="display:none"><div class="bar"><span><b>Rest</b> <span id="rt" class="big sm" style="margin:0"></span></span><button onclick="run.rest=0;updStr()">Skip</button></div></div>'+
 '<div class="row" style="margin:10px 0"><button onclick="addSheet()">＋ Add</button><button onclick="swapSheet(run.ci)">⇄ Swap</button><button onclick="sugSheet()">✨ Suggest</button><button onclick="listSheet()">✎ List</button></div>'+
 '<div class="card" style="padding:4px 12px">'+(up||'<p>Nothing queued.</p>')+'</div>'+
 '<div class="row" style="margin-top:10px"><button onclick="pause()" id="pz">'+(run.paused?"Resume":"Pause")+'</button><button onclick="done()">Finish</button></div><div style="height:130px"></div>');updStr()}
function updStr(){var r=run,e=function(i){return document.getElementById(i)};if(!e("tm"))return;
 e("tm").textContent=fmt(r.el);var p=Math.min(100,r.el/Math.max(1,r.tot)*100);if(e("pg"))e("pg").style.width=p+"%";
 var rs=e("rest");if(rs){rs.style.display=r.rest>0?"block":"none";if(e("rt"))e("rt").textContent=fmt(r.rest)}
 if(e("au"))e("au").textContent=auLabel();updHr();mpUpd()}
function hrLive(){if(HRACT.indexOf(cur.id)<0)return"";return'<div class="card" id="hrc" style="padding:10px"><div class="bar"><span>❤ <b id="hrb" style="font-size:24px">--</b> <small>bpm</small></span><span id="hrz" class="chip">--</span></div><div class="pb" style="margin-top:8px"><i id="hrp"></i></div><small>Simulated demo heart rate. The app reads your Watch or a chest strap.</small></div>'}
function updHr(){var b=document.getElementById("hrb");if(!b)return;var z=zoneOf(run.hr);b.textContent=Math.round(run.hr);document.getElementById("hrz").textContent=z<0?"Below Z1":ZN[z][0]+" "+ZN[z][1];document.getElementById("hrp").style.width=Math.min(100,run.hr/S.hr.max*100)+"%"}
function hrTarget(){var m=S.hr.max,id=cur.id,k=run.cur&&run.cur.k;
 if(id=="str")return m*(run.act>0?.76:(run.rest>0?.62:.58));
 if(isIv())return m*(k=="work"?.92:k=="rest"?.64:k=="warm-up"?.6:k=="cool-down"?.55:.7);
 return m*({run:.8,cyc:.72,walk:.56,box:.75,row:.75,swim:.7,ell:.7,stairs:.78,dance:.7}[id]||.7)}
function hrStep(dt){run.hr+=(hrTarget()-run.hr)*Math.min(1,dt*.08)+Math.sin(run.el*.9)*.15;if(run.act>0)run.act-=dt;
 run.hacc+=dt;if(run.hacc>=5){run.hacc=0;run.hrs.push(Math.round(run.hr))}
 var z=zoneOf(run.hr);if(z>=0)run.zt[z]+=dt}
/* ----- muscle map: front left, back right; primary vs secondary tint (masks from the Cadence app artwork) ----- */
var MMF=["abdominals","abductors","adductors","biceps","calves","chest","forearms","hip_flexors","neck","quadriceps","shoulders","tibialis","traps","triceps"],
 MMB=["abdominals","abductors","adductors","calves","forearms","glutes","hamstrings","lats","lower_back","middle_back","neck","quadriceps","rotator_cuff","shoulders","traps","triceps"],
 MMH={neck:"traps",tibialis:"calves",rotator_cuff:"middle_back",hip_flexors:"adductors"},MMC={p:"#ff5a36",s:"#ffc247"};
function mmRole(e){var r={};e.s.forEach(function(k){});e.i.forEach(function(k){r[k]="s"});e.d.forEach(function(k){r[k]="p"});return r}
function mmPanel(side,list,r){var L=list.map(function(m){var h=m,n=0;while(h&&!r[h]&&n++<3)h=MMH[h];if(!h||!r[h])return"";var u="url(img/m/"+side+"-"+m+".png)";
  return'<i style="background:'+MMC[r[h]]+';-webkit-mask-image:'+u+';mask-image:'+u+'"></i>'}).join("");
 return'<div class="mmp"><img src="img/m/base-'+side+'.png" alt="" loading="lazy">'+L+'<small>'+(side=="front"?"Front":"Back")+'</small></div>'}
function mmapR(r,pn,sn,lp,ls,cls){return'<div class="mm '+(cls||"")+'" role="img" aria-label="Muscles worked. '+esc(lp||"Primary")+': '+esc(pn)+'. '+esc(ls||"Secondary")+': '+esc(sn)+'."><div class="mmw">'+mmPanel("front",MMF,r)+mmPanel("back",MMB,r)+'</div><div class="mml"><span><b class="sw" style="background:'+MMC.p+'"></b>'+esc(lp||"Primary")+': '+esc(pn)+'</span><span><b class="sw" style="background:'+MMC.s+'"></b>'+esc(ls||"Secondary")+': '+esc(sn)+'</span></div></div>'}
function mmap(id,cls){var e=X(id);if(!e)return"";var nm=function(k){return e[k].map(mname).join(", ")||"none"};return mmapR(mmRole(e),nm("d"),nm("i"),"Primary","Secondary",cls)}
