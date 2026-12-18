/* ===== Ponumika V5 · progress: summary, per-activity pages, awards, notes ===== */
var PC=["#ff5a36","#35e4d4","#ffc247","#7a8cff","#e65fd0","#6fd86a","#ff8fa3","#4cc3ff","#b58cff","#c9a36b","#9be15d","#f07e3a","#58d5b0","#d4d4d4"],UNC="#6b7f88",DAY=864e5,PG={per:"week"};
var AUN={music:"Music",book:"Audiobook",pod:"Podcast",amb:"Ambient",none:"Cues only"},TB=["Morning","Afternoon","Evening","Night"],TBR=["5 am–noon","noon–5 pm","5–9 pm","9 pm–5 am"];
function hid(h){return h.id||(A.find(function(a){return a.n==h.n})||{}).id||"?"}
function hst(h){return h.st||(h.d-h.min*60000)}
function aOf(id){return A.find(function(a){return a.id==id})}
function dayStart(t){var d=new Date(t);d.setHours(0,0,0,0);return d.getTime()}
function inPer(h,per){var n=Date.now();if(per=="today")return h.d>=dayStart(n);if(per=="week")return h.d>=dayStart(n)-6*DAY;return true}
function dm(m){m=Math.round(m);return m>=60?(Math.round(m/6)/10)+" h":m+" min"}
function sum(L,f){return L.reduce(function(a,h){return a+(f(h)||0)},0)}
function tbOf(t){var h=new Date(t).getHours();return h>=5&&h<12?0:h>=12&&h<17?1:h>=17&&h<21?2:3}
function dstr(t){return new Date(t).toLocaleString(undefined,{weekday:"short",month:"short",day:"numeric",hour:"numeric",minute:"2-digit"})}
function aStats(id){var L=S.hist.filter(function(h){return hid(h)==id}),now=Date.now(),W=L.filter(function(h){return inPer(h,"week")}),m=sum(L,function(h){return h.min}),first=L.length?Math.min.apply(null,L.map(hst)):now,tb=[0,0,0,0];
 L.forEach(function(h){tb[tbOf(hst(h))]++});
 return{id:id,L:L,n:L.length,min:m,wn:W.length,wm:sum(W,function(h){return h.min}),avg:L.length?m/L.length:0,max:L.length?Math.max.apply(null,L.map(function(h){return h.min})):0,wk:m/60/Math.max(1,(now-first)/(7*DAY)),tb:tb,last:L.length?Math.max.apply(null,L.map(function(h){return h.d})):0}}
/* ---- awards ---- */
function ladder(id){var a=aOf(id),L=S.hist.filter(function(h){return hid(h)==id}),n=L.length,m=sum(L,function(h){return h.min}),o=[];
 [1,5,10,25,50].forEach(function(g){o.push({k:id+":s"+g,l:g==1?"First "+a.n+" session":g+" "+a.n+" sessions",c:n,g:g,u:"sessions"})});
 [1,5,10,25,50].forEach(function(g){o.push({k:id+":h"+g,l:g+(g==1?" hour":" hours")+" of "+a.n,c:m/60,g:g,u:"hours"})});
 o.forEach(function(b){b.e=b.c>=b.g});return o}
function globalBadges(){var days={},ids={};S.hist.forEach(function(h){days[dayStart(h.d)]=1;ids[hid(h)]=1});var ds=Object.keys(days).map(Number).sort(),best=0,run1=0,pv=null;
 ds.forEach(function(d){run1=pv!==null&&Math.round((d-pv)/DAY)==1?run1+1:1;best=Math.max(best,run1);pv=d});
 var o=[],tot=sum(S.hist,function(h){return h.min})/60,nv=Object.keys(ids).length;
 [3,7,14].forEach(function(g){o.push({k:"g:streak"+g,l:g+"-day streak",c:best,g:g,u:"days"})});
 [3,5,8].forEach(function(g){o.push({k:"g:var"+g,l:"Tried "+g+" different activities",c:nv,g:g,u:"activities"})});
 [10,25,100].forEach(function(g){o.push({k:"g:tot"+g,l:g+" hours active in total",c:tot,g:g,u:"hours"})});
 o.forEach(function(b){b.e=b.c>=b.g});return o}
function allBadges(){var o=[];A.forEach(function(a){o=o.concat(ladder(a.id))});return o.concat(globalBadges())}
function badgeKeys(){return allBadges().filter(function(b){return b.e}).map(function(b){return b.k})}
function badgeLabel(k){var b=allBadges().find(function(x){return x.k==k});return b?b.l:k}
function nextBadge(L){var c=L.filter(function(b){return!b.e}).sort(function(a,b){return b.c/b.g-a.c/a.g});return c[0]}
function badgeRow(b){var p=Math.min(100,b.c/b.g*100);return'<div style="margin:8px 0;opacity:'+(b.e?1:.8)+'"><div class="bar"><span>'+(b.e?"🏅":"🔒")+' '+esc(b.l)+'</span><small>'+(b.e?"earned":(Math.round(b.c*10)/10)+" / "+b.g+" "+b.u)+'</small></div>'+(b.e?'':'<div class="pb"><i style="width:'+p+'%"></i></div>')+'</div>'}
/* ---- pie ---- */
function pieHtml(per){var m={},first=Date.now();S.hist.forEach(function(h){if(!inPer(h,per))return;var id=hid(h);m[id]=(m[id]||0)+h.min;first=Math.min(first,hst(h))});
 var days=per=="today"?1:per=="week"?7:Math.max(1,Math.ceil((Date.now()-first)/DAY)),wake=(S.wake||16)*60*days,rows=Object.keys(m).map(function(id){var a=aOf(id),i=A.indexOf(a);return{l:a?a.e+" "+a.n:id,min:m[id],col:PC[(i<0?13:i)%PC.length]}}).sort(function(a,b){return b.min-a.min}),tr=sum(rows,function(r){return r.min}),unc=Math.max(0,wake-tr);
 rows.push({l:"Uncategorized",min:unc,col:UNC});var tot=tr+unc||1,acc=0,st=rows.map(function(r){var a=acc/tot*100;acc+=r.min;return r.col+" "+a.toFixed(2)+"% "+(acc/tot*100).toFixed(2)+"%"}).join(",");
 return'<div class="pie" role="img" aria-label="Time by activity: '+esc(rows.map(function(r){return r.l+" "+Math.round(r.min/tot*100)+"%"}).join(", "))+'" style="background:conic-gradient('+st+')"><span>'+dm(tr)+'<br><small>logged</small></span></div>'+
 rows.map(function(r){return'<div class="fit"><span><b class="sw" style="background:'+r.col+'"></b>'+esc(r.l)+'</span><span><b>'+dm(r.min)+'</b> <small>'+Math.round(r.min/tot*100)+'%</small></span></div>'}).join("")+
 '<div class="bar" style="margin-top:8px"><small>Waking hours per day (for Uncategorized)</small><span><button aria-label="Fewer waking hours" onclick="S.wake=Math.max(8,(S.wake||16)-1);save();prog()">−</button> <b>'+(S.wake||16)+'</b> <button aria-label="More waking hours" onclick="S.wake=Math.min(20,(S.wake||16)+1);save();prog()">+</button></span></div><small>Uncategorized is waking time you did not log with the app.</small>'}
/* ---- summary page ---- */
function prog(){stop();run=null;mpUpd();var H=S.hist,pers=[["today","Today"],["week","This week"],["all","All time"]],
 cards=A.map(function(a){return aStats(a.id)}).sort(function(a,b){return b.wm-a.wm||b.min-a.min}),G=globalBadges(),AB=allBadges(),earned=AB.filter(function(b){return b.e}).length,hasDemo=H.some(function(h){return h.demo}),real=H.some(function(h){return!h.demo});
 $(tabs("p")+'<h1>Your progress</h1>'+(H.length?'':'<div class="card"><p>No sessions yet. Finish one (try 30× fast) or preview this page with sample history.</p></div>')+
 '<div class="row">'+pers.map(function(p){return'<button class="'+(PG.per==p[0]?"on":"")+'" onclick="PG.per=\''+p[0]+'\';prog()">'+p[1]+'</button>'}).join("")+'</div>'+
 '<div class="card">'+pieHtml(PG.per)+'</div>'+
 '<div class="card"><div class="bar"><b>🏅 Awards</b><small>'+earned+' of '+AB.length+' earned</small></div>'+AB.filter(function(b){return b.e}).slice(-6).reverse().map(function(b){return'<span class="chip c2" style="margin:4px 4px 0 0;display:inline-block">'+esc(b.l)+'</span>'}).join("")+(earned?'':'<small>Finish a session to earn your first award.</small>')+'</div>'+
 '<h2>By activity</h2>'+cards.map(function(s){var a=aOf(s.id),nb=nextBadge(ladder(s.id)),ear=ladder(s.id).filter(function(b){return b.e}).length;
  return'<button class="card" style="width:100%;text-align:left;display:block" onclick="progAct(\''+s.id+'\')" aria-label="'+esc(a.n)+' details"><div class="bar"><b>'+a.e+' '+esc(a.n)+'</b><span aria-hidden="true">›</span></div>'+
  (s.n?'<small>This week: '+s.wn+' session'+(s.wn==1?'':'s')+' · '+dm(s.wm)+'<br>All time: '+s.n+' · '+dm(s.min)+'</small>':'<small>No sessions yet</small>')+
  (nb?'<div style="margin-top:8px"><div class="bar"><small>🏅 '+ear+' of 10 · next: '+esc(nb.l)+'</small></div><div class="pb" style="margin-top:4px"><i style="width:'+Math.min(100,nb.c/nb.g*100)+'%"></i></div></div>':'<small>🏅 All awards earned</small>')+'</button>'}).join("")+
 (S.fit?fitHtml(S.fit):'')+regHtml()+
 '<h2>Data</h2><div class="card">'+(real||!hasDemo?'':'')+(hasDemo?'<button style="width:100%;margin-bottom:8px" onclick="demoOff()">Remove sample history</button>':'<button style="width:100%;margin-bottom:8px" onclick="demoOn()">Load sample history (preview)</button>')+(H.length?'<button style="width:100%" onclick="if(this.dataset.s){S.hist=[];S.fit=null;save();prog()}else{this.dataset.s=1;this.textContent=\'Tap again to clear all history\'}">Clear all history</button>':'')+'<p class="note">Everything stays on this device. Demo-speed sessions log simulated minutes; heart rate is simulated. Popular programs are templates with no research claim.</p></div>')}
/* ---- per-activity detail ---- */
function bars(vals,labs,h){var mx=Math.max.apply(null,vals.concat([1]));return'<div style="display:flex;gap:6px;align-items:flex-end;height:'+(h||110)+'px">'+vals.map(function(v,i){return'<div style="flex:1;display:flex;flex-direction:column;justify-content:flex-end;align-items:center;height:100%"><small>'+(v?Math.round(v):"")+'</small><div style="width:100%;height:'+Math.max(3,v/mx*((h||110)-40))+'px;background:var(--acc);border-radius:4px"></div><small>'+labs[i]+'</small></div>'}).join("")+'</div>'}
function progAct(id){var a=aOf(id),s=aStats(id),now=Date.now(),L=s.L,days=[],dl=[],wk=[],wl=[],i;stop();run=null;mpUpd();
 for(i=6;i>=0;i--){var d0=dayStart(now)-i*DAY;days.push(sum(L.filter(function(h){return h.d>=d0&&h.d<d0+DAY}),function(h){return h.min}));dl.push(new Date(d0).toLocaleDateString(undefined,{weekday:"narrow"}))}
 for(i=7;i>=0;i--){var w1=dayStart(now)+DAY-i*7*DAY,w0=w1-7*DAY;wk.push(sum(L.filter(function(h){return h.d>=w0&&h.d<w1}),function(h){return h.min}));wl.push(i?"-"+i+"w":"now")}
 var tbm=Math.max.apply(null,s.tb),top=s.tb.indexOf(tbm),au={};L.forEach(function(h){var k=h.au||"none";au[k]=(au[k]||0)+h.min});
 var lad=ladder(id),notes=L.filter(function(h){return h.note}).slice().sort(function(x,y){return y.d-x.d});
 $('<div class="bar"><button onclick="prog()">‹ Progress</button><b>'+a.e+' '+esc(a.n)+'</b><span></span></div>'+
 '<div class="hero" style="'+bg(a)+'"><h1 style="margin:0;color:#fff">'+esc(a.n)+'</h1></div>'+
 (s.n?'':'<div class="card"><p>No sessions yet. Plan one to start your history.</p></div>')+
 '<div class="grid"><div class="card"><small>This week</small><div class="big" style="font-size:30px">'+s.wn+'</div><small>sessions · '+dm(s.wm)+'</small></div><div class="card"><small>All time</small><div class="big" style="font-size:30px">'+s.n+'</div><small>sessions · '+dm(s.min)+'</small></div></div>'+
 (s.n?'<div class="card"><div class="fit"><span>Average session</span><b>'+dm(s.avg)+'</b></div><div class="fit"><span>Longest session</span><b>'+dm(s.max)+'</b></div><div class="fit"><span>Average per week</span><b>'+(Math.round(s.wk*10)/10)+' h</b></div><div class="fit"><span>Most common start time</span><b>'+TB[top]+'</b></div><div class="fit"><span>Last session</span><b>'+dstr(s.last)+'</b></div></div>'+
  '<h2>When you start</h2><div class="card">'+s.tb.map(function(c,k){return'<div style="margin:6px 0"><div class="bar"><span>'+TB[k]+' <small>'+TBR[k]+'</small></span><b>'+c+'</b></div><div class="pb"><i style="width:'+Math.round(c/s.n*100)+'%"></i></div></div>'}).join("")+'</div>'+
  '<h2>Last 7 days (min)</h2><div class="card">'+bars(days,dl)+'</div><h2>Last 8 weeks (min)</h2><div class="card">'+bars(wk,wl)+'</div>':'')+
 detailFor(id,s)+
 (Object.keys(au).length&&s.n?'<h2>Audio</h2><div class="card">'+Object.keys(au).sort(function(x,y){return au[y]-au[x]}).map(function(k){return'<div class="fit"><span>'+(AUN[k]||k)+'</span><b>'+dm(au[k])+'</b></div>'}).join("")+'</div>':'')+
 '<h2>Awards</h2><div class="card">'+lad.map(badgeRow).join("")+'</div>'+
 (notes.length?'<h2>'+(id=="cook"?"Notes &amp; recipes":"Notes")+'</h2>'+notes.slice(0,12).map(function(h){return'<div class="card"><small>'+dstr(hst(h))+' · '+dm(h.min)+'</small><p style="margin:4px 0;color:var(--ink)">'+esc(h.note)+'</p></div>'}).join(""):(id=="cook"?'<h2>Notes &amp; recipes</h2><div class="card"><small>Add a note when a cooking session ends and it shows up here.</small></div>':''))+
 (L.length?'<h2>Recent sessions</h2>'+L.slice(-6).reverse().map(function(h){return'<div class="card"><b>'+dm(h.min)+'</b> <small>· '+dstr(hst(h))+(h.sets?' · '+h.sets+' sets':'')+(h.hr?' · avg '+h.hr+' bpm':'')+'</small></div>'}).join(""):'')+
 '<button class="pri" onclick="setup(\''+id+'\')">Plan a '+esc(a.n.toLowerCase())+' session</button><div style="height:24px"></div>')}
function detailFor(id,s){if(!s.n)return"";
 if(id=="str")return strDetail(s);
 if(HRACT.indexOf(id)>=0)return cardioDetail(id,s);
 if(id=="cook")return'<h2>Cooking time</h2><div class="card"><div class="fit"><span>Average time per cook</span><b>'+dm(s.avg)+'</b></div><div class="fit"><span>Sessions with notes</span><b>'+s.L.filter(function(h){return h.note}).length+' of '+s.n+'</b></div></div>';
 if(id=="study")return'<h2>Study habits</h2><div class="card"><div class="fit"><span>Average time per study</span><b>'+dm(s.avg)+'</b></div><div class="fit"><span>Average hours per week</span><b>'+(Math.round(s.wk*10)/10)+' h</b></div><div class="fit"><span>Most common start</span><b>'+TB[s.tb.indexOf(Math.max.apply(null,s.tb))]+'</b></div></div>';
 return""}
function cardioDetail(id,s){var zt=[0,0,0,0,0],hr=s.L.filter(function(h){return h.hr});s.L.forEach(function(h){if(h.zt)h.zt.forEach(function(v,k){zt[k]+=v})});
 return'<h2>Cardio</h2><div class="card"><div class="fit"><span>Average heart rate</span><b>'+(hr.length?Math.round(sum(hr,function(h){return h.hr})/hr.length)+" bpm":"no data")+'</b></div><div class="fit"><span>Sessions with HR</span><b>'+hr.length+'</b></div></div><h2>Time in zones</h2><div class="card">'+zoneBars(zt)+'<small>Heart rate is simulated in this demo. Distance and pace need GPS from the real app.</small></div>'}
function strDetail(s){var sets=sum(s.L,function(h){return h.sets}),vol=sum(s.L,function(h){return h.vol}),ex={},wc={},W=s.L.filter(function(h){return inPer(h,"week")});
 s.L.forEach(function(h){(h.ex||[]).forEach(function(x){var o=ex[x.id]=ex[x.id]||{n:0,best:null,e1:0};x.s.forEach(function(q){o.n++;var e1=q[0]*(1+q[1]/30);if(e1>=o.e1){o.e1=e1;o.best=q}})})});
 if(DATA=="ok")W.forEach(function(h){(h.ex||[]).forEach(function(x){var e=X(x.id);if(!e)return;e.d.forEach(function(k){wc[k]=(wc[k]||0)+x.s.length});e.i.forEach(function(k){wc[k]=(wc[k]||0)+x.s.length*.5})})});
 var top=Object.keys(ex).sort(function(a,b){return ex[b].n-ex[a].n}).slice(0,8),r={},pn=[],sn=[];Object.keys(wc).forEach(function(k){if(wc[k]>=6){r[k]="p";pn.push(mname(k))}else if(wc[k]>0){r[k]="s";sn.push(mname(k))}});
 var mgr=MG.map(function(g){return[g[0],Math.max.apply(null,g[1].map(function(k){return wc[k]||0}))]});
 return'<h2>Resistance training</h2><div class="card"><div class="fit"><span>Total sets</span><b>'+sets+'</b></div><div class="fit"><span>Total volume</span><b>'+Math.round(vol).toLocaleString()+' '+S.unit+'-reps</b></div><div class="fit"><span>Average volume per session</span><b>'+Math.round(vol/s.n).toLocaleString()+'</b></div><div class="fit"><span>Average sets per session</span><b>'+Math.round(sets/s.n*10)/10+'</b></div></div>'+
 (top.length?'<h2>Top exercises</h2><div class="card">'+top.map(function(id){var o=ex[id],e=X(id);return'<div class="fit"><span><b>'+esc(e?e.n:id.replace(/_/g," "))+'</b><br><small>'+o.n+' sets · best '+o.best[0]+' '+S.unit+' × '+o.best[1]+' (est. 1RM '+Math.round(o.e1)+')</small></span></div>'}).join("")+'<small>Estimated 1RM uses the Epley formula, a rough guide only.</small></div>':'')+
 '<h2>This week by muscle</h2><div class="card">'+mgr.map(function(x){return'<div style="margin:6px 0"><div class="bar"><span>'+x[0]+'</span><b>'+Math.round(x[1]*10)/10+'</b></div><div class="pb"><i style="width:'+Math.min(100,x[1]/10*100)+'%"></i></div></div>'}).join("")+'<small>Credited sets in the last 7 days (direct 1.0, indirect 0.5). A common target is about 10 per muscle per week; it is a guide, not a rule.</small>'+
 (DATA=="ok"?mmapR(r,pn.join(", ")||"none",sn.join(", ")||"none","6+ credited sets","Some work"):'')+'</div>'}
/* ---- sample history ---- */
function demoOn(){var r=1337,rnd=function(){r=(r*1664525+1013904223)%4294967296;return r/4294967296},pk=function(a){return a[Math.floor(rnd()*a.length)]},
 W=[["str",5],["run",3],["walk",4],["cyc",2],["row",1],["swim",1],["ell",1],["stairs",1],["read",3],["med",3],["yoga",2],["clean",2],["laundry",1],["yard",2],["study",6],["tasks",4],["cook",4],["drive",3],["sleep",3],["box",1]],tw=sum(W,function(x){return x[1]}),
 MR={str:[35,60],run:[20,45],walk:[20,50],cyc:[30,60],row:[20,40],swim:[20,45],ell:[20,40],stairs:[10,25],read:[20,60],med:[10,25],yoga:[20,40],clean:[25,60],laundry:[15,40],yard:[30,90],study:[25,90],tasks:[30,75],cook:[30,60],drive:[15,60],sleep:[20,40],box:[20,30]},
 AU={str:["music"],run:["music","pod"],walk:["pod","book","music"],cyc:["music","pod"],row:["music"],swim:["none"],ell:["music"],stairs:["music"],read:["amb","none"],med:["amb","none"],yoga:["amb","none"],clean:["music","pod","book"],laundry:["music","pod","book"],yard:["pod","music"],study:["amb","music","none","amb"],tasks:["music","none","amb"],cook:["pod","music"],drive:["book","pod"],sleep:["amb","book"],box:["music"]},
 NT=["Chili: smoked paprika worked, keep it","Sheet-pan salmon, 12 min at 425","Pasta e fagioli, great recipe, double the beans","Stir-fry with leftover rice, too salty","Banana bread, good with walnuts","Roast chicken thighs, 40 min at 425"],
 SX=[["Barbell_Squat",185],["Barbell_Bench_Press_-_Medium_Grip",135],["Bent_Over_Barbell_Row",115],["Barbell_Shoulder_Press",85],["Barbell_Deadlift",225],["Barbell_Curl",60]],out=[],now=Date.now();
 for(var d=44;d>=0;d--){var k=rnd()<.22?0:rnd()<.55?1:2;for(var q=0;q<k;q++){var x=rnd()*tw,id,c=0;for(var j=0;j<W.length;j++){c+=W[j][1];if(x<c){id=W[j][0];break}}
  var a=aOf(id),mr=MR[id],min=Math.round(mr[0]+rnd()*(mr[1]-mr[0])),hr=id=="study"?(rnd()<.6?18+rnd()*4:8+rnd()*3):id=="cook"?17+rnd()*2:id=="sleep"?21.5+rnd():id=="drive"?(rnd()<.5?7.5:17)+rnd()*1.2:(rnd()<.6?6+rnd()*3:17+rnd()*3),st=dayStart(now)-d*DAY+Math.round(hr*36e5);
  if(st+min*6e4>now)continue;var h={n:a.n,id:id,min:min,cues:Math.round(min/6),d:st+min*6e4,st:st,au:pk(AU[id]),demo:1};
  if(HRACT.indexOf(id)>=0){var base=({str:.6,run:.8,cyc:.72,walk:.56,box:.75,row:.75,swim:.7,ell:.7,stairs:.78})[id],hv=Math.round(S.hr.max*(base+rnd()*.05)),w=[.1,.3,.35,.2,.05];if(id=="walk")w=[.5,.4,.1,0,0];h.hr=hv;h.zt=w.map(function(f){return Math.round(f*min*60)})}
  if(id=="str"){var n=3+Math.floor(rnd()*3),ex=[];for(var e=0;e<n;e++){var sx=SX[(e+Math.floor(rnd()*2))%SX.length],ss=[],ns=3+Math.floor(rnd()*2),wt=Math.round(sx[1]*(1+(44-d)*.004)/5)*5;for(var t=0;t<ns;t++)ss.push([wt,5+Math.floor(rnd()*6),7+Math.floor(rnd()*3)]);ex.push({id:sx[0],s:ss})}h.ex=ex;h.sets=sum(ex,function(z){return z.s.length});h.vol=sum(ex,function(z){return sum(z.s,function(w){return w[0]*w[1]})})}
  if(id=="cook"&&rnd()<.6)h.note=pk(NT);if(id=="study"&&rnd()<.2)h.note=pk(["Chapter 4 review done","Flashcards, 30 new","Practice problems, weak on proofs"]);
  out.push(h)}}
 S.hist=out.concat(S.hist.filter(function(h){return!h.demo})).sort(function(a,b){return a.d-b.d}).slice(-200);save();prog()}
function demoOff(){S.hist=S.hist.filter(function(h){return!h.demo});save();prog()}
