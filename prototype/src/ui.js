/* ===== Ponumika V5 · ui: home, setup, session, mini player, music search, HR zones, FIT, progress ===== */
var $id=function(i){return document.getElementById(i)};
A[0].sub="Photos · planner · sets & rests";
function speak(t,k){if(!run||run.fin)return;if(k=="tip"&&S.pref.tf=="safety")return;say(t)}
/* ---- music catalog (sample data standing in for Platterhead libraries) ---- */
var ALB=[["Night Shift","Harbor Lane",[12,13,14,15]],["Long Miles","Field Notes",[17,18,19,16]],["Low Light","Quiet Hours Co.",[0,1,2,3,4,5]],["Slow Roads","Mile Marker",[6,7,8,9,10,11]]];
var PLS=[["Gym Floor",[14,15,16,13,12]],["Easy Morning",[0,3,4,6,7]],["Steady Run",[17,18,19,17]],["Deep Focus",[0,1,2,3,5]]];
var KL={track:"Track",album:"Album",playlist:"Playlist"},MR=[];
function musFind(){var q=(sel.mq||"").toLowerCase().trim(),t=sel.mt||"all",out=[],m=function(s){return!q||s.toLowerCase().indexOf(q)>=0};
 if(t=="all"||t=="album")ALB.forEach(function(a){if(m(a[0]+" "+a[1]))out.push({k:"album",n:a[0],sub:a[1]+" · "+a[2].length+" tracks",idx:a[2]})});
 if(t=="all"||t=="playlist")PLS.forEach(function(a){if(m(a[0]))out.push({k:"playlist",n:a[0],sub:a[1].length+" tracks · sample playlist",idx:a[1]})});
 if(t=="all"||t=="track")TR.forEach(function(x,i){if(m(x[0]+" "+x[1]))out.push({k:"track",n:x[0],sub:x[1]+" · "+x[2]+" BPM · "+x[3],idx:[i]})});
 return out.slice(0,q?12:9)}
function musList(){var el=$id("msr");if(!el)return;MR=musFind();el.innerHTML=MR.length?MR.map(function(r,i){return'<div class="fit" style="cursor:pointer;align-items:center" onclick="musPick('+i+')"><span><b>'+esc(r.n)+'</b> <small>'+KL[r.k]+'</small><br><small>'+esc(r.sub)+'</small></span><span aria-hidden="true">▶</span></div>'}).join(""):'<small>No matches in the sample catalog.</small>'}
function musPick(i){sel.pk=MR[i];draw()}
function musQ(v){sel.mq=v;musList()}
var _bmix=buildMix;
buildMix=function(){if(!sel.pk)return _bmix();var ix=sel.pk.idx,n=ix.length==1?1:Math.max(ix.length,Math.round(sel.min/4)),out=[];
 for(var i=0;i<n;i++){var t=TR[ix[i%ix.length]];out.push({n:t[0],src:t[1],bpm:t[2],key:t[3],en:t[4],why:"From your pick: "+sel.pk.n})}return out};
/* ---- state init per activity ---- */
function pick(k,v){sel[k]=v;draw()}
function initSel(id,l){l=l||{};return{open:!!l.open,amb:l.amb||"rain",sp:l.sp||1,bk:l.bk||0,pr:l.pr||0,ms:l.ms||"all",ex:l.ex||0,iv:!!l.iv,min:l.min||(cur.id=="med"?10:30),au:l.au||(cur.mode=="voice"?"book":["sleep"].indexOf(cur.id)>=0?"amb":cur.id=="swim"?"none":"music"),pk:l.pk||null,mq:"",mt:"all",kp:!!l.kp,sl:0}}
function setup(id){cur=A.find(function(a){return a.id==id});var l=S.last.id==id?S.last:{};sel=initSel(id,l);
 if(id=="str"&&DATA=="ok"&&!PL.items.length){PL.items=suggestPlan(PL.goal,sel.min);PL.src=PL.items.length?"Suggested · "+GOALS[PL.goal].n+" · "+sel.min+" min":""}
 draw()}
function quick(){cur=A.find(function(a){return a.id==S.last.id});sel=initSel(cur.id,S.last);go()}
/* ---- home ---- */
function home(){stop();run=null;mpUpd();var rec=S.hist.slice(-3).reverse(),L=S.last.id&&A.find(function(a){return a.id==S.last.id});
 $(tabs("t")+'<h1>What are you doing today?</h1><p>One tap to start. Guidance and audio run together.</p>'+
 (L?'<button class="pri" style="margin-top:6px" onclick="quick()">Resume: '+L.e+' '+L.n+(L.id=="str"?'':' · '+S.last.min+' min')+'</button>':'')+
 sugHtml()+'<h2>Activities</h2><div class="grid">'+A.map(function(a){return'<button class="tile" style="'+bg(a)+'" onclick="setup(\''+a.id+'\')"><span>'+a.e+'</span>'+a.n+'<small>'+a.sub+'</small></button>'}).join("")+'</div>'+
 (rec.length?'<h2>Recent</h2>'+rec.map(function(h){return'<div class="card">'+esc(h.n)+' · '+h.min+' min · '+(h.sets?h.sets+' sets':h.cues+' tips heard')+'</div>'}).join(""):"")+
 '<p class="note">Music is synthesized in your browser to demo tempo matching. Tips are general guidance, not medical advice.</p>')}
/* ---- setup ---- */
var AMBA=["study","sleep","yoga","med","read"],AMB={rain:["Rain","🌧","speakwithanimals"],ocean:["Ocean waves","🌊","Nox_Sound"],stream:["Flowing water","💧","eardeer"]};
function durHtml(){if(!isIv())return'<h2>How long?</h2><div class="row">'+[15,30,45,60].map(function(m){return'<button class="'+(!sel.open&&sel.min==m?"on":"")+'" onclick="sel.open=false;pick(\'min\','+m+')">'+m+'</button>'}).join("")+''+(cur.id=="str"?"":'<button class="'+(sel.open?"on":"")+'" onclick="sel.open=true;sel.min=30;draw()">∞ Until I end</button>')+'</div>'+(sel.open&&cur.id!="str"?'<small>Runs until you tap Finish. Tips repeat every 30 minutes.</small>':'');
 var p=PR[sel.pr];sel.open=false;sel.min=Math.max(1,Math.round(hiitP(sel.pr).tot/60));return'<h2>Protocol</h2><div class="row">'+PR.map(function(x,i){return'<button class="'+(sel.pr==i?"on":"")+'" onclick="pick(\'pr\','+i+')">'+x.n+'</button>'}).join("")+'</div><div class="card"><b>'+p.n+'</b> · about '+sel.min+' min<br><small>'+srcLine(p.s)+'</small><p class="note">All-out protocols are for experienced exercisers and are not medical advice. Structures and citations follow the Cladiron workout app’s protocol list.</p></div>'}
function hrMax(d){S.hr.max=Math.max(120,Math.min(220,S.hr.max+d));save();draw()}
var ZAIM={str:"mostly Z2–Z3 between sets, brief Z4 on hard sets",run:"Z2 for easy runs, Z4 for tempo work",cyc:"Z2–Z3 steady",box:"Z3–Z4 in rounds, Z2 in rest",hiit:"Z4–Z5 in work, Z1–Z2 in recovery",walk:"Z1–Z2"};
function zoneRows(m){return ZN.map(function(z){return'<div class="fit"><span><b>'+z[0]+'</b> '+z[1]+'<br><small>'+Math.round(z[2]*100)+'–'+Math.min(100,Math.round(z[3]*100))+'% of max</small></span><b>'+Math.round(m*z[2])+'–'+(z[3]>1?m:Math.round(m*z[3]))+'</b></div>'}).join("")}
function hrPanel(){if(HRACT.indexOf(cur.id)<0)return"";var m=S.hr.max;
 return'<details class="card" ontoggle="UI.hr=this.open?1:0"'+(UI.hr?" open":"")+'><summary><b>Heart-rate zones</b> <small>· max '+m+' bpm</small></summary><div class="bar" style="margin-top:8px"><span>Max HR</span><span><button aria-label="Lower max heart rate" onclick="hrMax(-5)">−</button> <b>'+m+'</b> bpm <button aria-label="Raise max heart rate" onclick="hrMax(5)">+</button></span></div>'+zoneRows(m)+'<small>Aim for '+ZAIM[cur.id]+'. Zones are % of max HR. Demo HR is simulated; the app reads Apple Watch or a chest strap. Not medical advice.</small></details>'}
function setUnit(u){S.unit=u;save();draw()}
function draw(){var au={music:"Music",book:"Audiobook",pod:"Podcast",none:"Cues only"},isS=cur.id=="str";if(AMBA.indexOf(cur.id)>=0)au={music:"Music",amb:"Ambient",book:"Audiobook",pod:"Podcast",none:"Cues only"};
 $('<div class="bar"><button onclick="home()">‹ Back</button><b>'+cur.e+' '+cur.n+'</b><span></span></div>'+heroEx()+
 (isS?durHtml().replace("How long?","Session length (used by Suggest)")+strPanel()+'<h2>Units</h2><div class="row"><button class="'+(S.unit=="lb"?"on":"")+'" onclick="setUnit(\'lb\')">lb</button><button class="'+(S.unit=="kg"?"on":"")+'" onclick="setUnit(\'kg\')">kg</button></div>':durHtml())+
 '<h2>Audio</h2><div class="row">'+Object.keys(au).map(function(k){return'<button class="'+(sel.au==k?"on":"")+'" onclick="pick(\'au\',\''+k+'\')">'+au[k]+'</button>'}).join("")+'</div>'+audioPanel()+hrPanel()+
 (isS?'<div class="card"><small>Each exercise is announced by voice with its first form cue. Edit the list any time, even mid-workout.</small></div>':
 '<div class="card"><small>'+cur.cues.length+' timed tips will play over your audio, which lowers while they speak.</small></div><details class="card"><summary>Tips &amp; sources</summary>'+cur.cues.map(function(c,i){var x=exo(i,c[2]);return'<p><b>'+c[1]+'</b> · '+x[0]+'<br><small>'+srcLine(x[1]?null:SRC[(CITE[cur.id]||[])[i]])+'</small></p>'}).join("")+'</details>')+
 '<button style="width:100%" onclick="testSound()">🔊 Test sound</button><p class="note">No sound? Switch off the silent switch (iPhone) and raise media volume.</p>'+
 prefHtml()+'<h2>Demo speed</h2><div class="row"><button class="'+(speed==1?"on":"")+'" onclick="speed=1;draw()">Real time</button><button class="'+(speed==30?"on":"")+'" onclick="speed=30;draw()">30× fast</button></div>'+
 '<button class="pri" onclick="go()">Start</button>');musList()}
function audioPanel(){var a=sel.au;
 if(a=="music"){var mx=buildMix(),types=[["all","All"],["track","Tracks"],["album","Albums"],["playlist","Playlists"]];
  return'<div class="card"><small>Music · Platterhead Sound Index (sample catalog; BPM, key and energy are illustrative)</small>'+
  '<input type="search" placeholder="Search tracks, albums, playlists" value="'+esc(sel.mq)+'" oninput="musQ(this.value)" aria-label="Search music" style="margin:8px 0">'+
  '<div class="row">'+types.map(function(t){return'<button class="'+((sel.mt||"all")==t[0]?"on":"")+'" onclick="sel.mt=\''+t[0]+'\';draw()">'+t[1]+'</button>'}).join("")+'</div><div id="msr"></div>'+
  (sel.pk?'<div class="card" style="margin-top:10px"><small>Your pick</small><div class="bar"><span><b>'+esc(sel.pk.n)+'</b> <small>'+KL[sel.pk.k]+'</small></span><button onclick="sel.pk=null;draw()">Clear</button></div></div>':
   '<h2>Or let it build a mix</h2>'+chips("ms",["all","Curated","Jamendo","Local"],function(v){return v=="all"?"All sources":v})+(cur.bpm?'<p>Target <b>'+cur.bpm+' BPM</b> · energy '+(CV[cur.id]==1?"warm up, peak, cool down":CV[cur.id]==2?"winding down":"steady")+'</p>':'<p>Soft pads only while driving.</p>'))+
  mx.slice(0,5).map(function(t,i){return'<div class="fit"><span>'+(i+1)+'. '+esc(t.n)+' <small>'+t.src+'</small><br><small>'+esc(t.why)+'</small></span><b>'+t.bpm+' · '+t.key+'</b></div>'}).join("")+(mx.length>5?'<small>+'+(mx.length-5)+' more tracks</small>':'')+
  '<div class="fit" style="cursor:pointer" onclick="sel.kp=!sel.kp;draw()"><span>'+(sel.kp?"☑":"☐")+' Keep Playing after the session ends</span></div></div>'}
 if(a=="amb"){return'<div class="card"><small>Ambient · Tonearm’s bundled CC0 loops, seamless and offline</small>'+Object.keys(AMB).map(function(k){return'<button style="width:100%;margin:6px 0;text-align:left" class="'+(sel.amb==k?"on":"")+'" onclick="pick(\'amb\',\''+k+'\')">'+AMB[k][1]+' '+AMB[k][0]+' <small>· '+AMB[k][2]+' (Freesound, CC0)</small></button>'}).join("")+'<small>Plays continuously and ducks under spoken tips. '+lnk("https://github.com/johnarleyburns/parso-tonearm/blob/main/Resources/Audio/ATTRIBUTION.md","Attribution")+'</small></div>'}
 if(a=="book"){var b=BK[sel.bk]||BK[0],pos=S.bk[b[0]]||0,e=chAt(b[3],pos+sel.min*sel.sp),p=chAt(b[3],pos);
  return'<div class="card"><small>Audiobooks · Voxglass features: exact resume, per-book speed, sleep timer, bookmarks (sample chapter lengths)</small>'+chips("bk",[0,1,2,3,4],function(i){return BK[i][0]})+'<small>'+b[1]+'</small>'+chips("sp",[1,1.25,1.5,2],function(v){return v+"×"})+'<p>'+(p?'Resumes at <b>Ch. '+p[0]+'</b> ('+p[1]+' min in)':'Finished; starts over')+' · ends near '+(e?'<b>Ch. '+e[0]+'</b>':'<b>the end of the book</b>')+'</p><small>A mini player with seek, speed, sleep timer and bookmarks stays on screen during the session.</small></div>'}
 if(a=="pod"){var left=sel.min;return'<div class="card"><small>Podcasts · Apple Podcasts directory and show feeds, our own player UI (sample shows)</small>'+chips("sp",[1,1.25,1.5,2],function(v){return v+"×"})+POD.map(function(x){var m=x[2]/sel.sp,ok=m<=left;if(ok)left-=m;return'<div class="fit"><span>'+(ok?"✓ ":"")+x[1]+'<br><small>'+x[0]+'</small></span><b>'+Math.round(m)+'m</b></div>'}).join("")+'</div>'}
 return""}
function auLabel(){return sel.au=="music"?"♪ "+(run.mix?run.mix[run.ti].bpm:(cur.bpm||60))+" BPM":sel.au=="none"?"cues only":sel.au=="amb"?AMB[sel.amb][1]+" "+AMB[sel.amb][0]:sel.au=="book"?"📖 "+(BK[sel.bk]||BK[0])[0]:"🎙 podcast"}
/* ---- session ---- */
function go(){
 if(cur.id=="str"){if(DATA!="ok"){draw();return}if(!PL.items.length)PL.items=suggestPlan(PL.goal,sel.min||30);if(!PL.items.length){draw();return}PL.items.forEach(function(it){it.done=[]});sel.min=estMin(PL.items)}
 if(isIv())sel.min=Math.max(1,Math.round(hiitP(sel.pr).tot/60));
 S.last={id:cur.id,min:sel.min,open:!!sel.open,amb:sel.amb,au:sel.au,ex:sel.ex||0,sp:sel.sp,bk:sel.bk,pr:sel.pr,iv:!!sel.iv,ms:sel.ms,pk:sel.pk,kp:sel.kp};save();stop();var tot=sel.min*60;
 var op=!!sel.open&&!isIv()&&cur.id!="str",base=op?1800:tot,reps=op?8:1;if(op)tot=base*reps;
 run={open:op||cur.id=="str",tot:tot,el:0,n:0,paused:false,cues:cur.id=="str"?[]:[].concat.apply([],Array.apply(null,Array(reps)).map(function(_,k){return cur.cues.map(function(c,i){var x=exo(i,c[2]);return{t:c[0]*base+k*base,k:c[1],x:x[0],s:x[1]?undefined:SRC[(CITE[cur.id]||[])[i]],skip:skp(c[1],i)}})})),cur:null,t0:Date.now(),
  hr:S.hr.max*.5,hrs:[],hacc:0,zt:[0,0,0,0,0],act:0,rest:0,ci:0,sets:[],in:null,bp:0,pp:0,boff:0,aud:true,laps:[],slAt:0,fin:false};
 run.sk=cur.id+(cur.ex?":"+(sel.ex||0):"");run.sd=[];run.lg=[];
 if(isIv()){var hp=hiitP(sel.pr);run.tot=hp.tot;run.cues=hp.cues}
 if(sel.au=="music"){run.mix=buildMix();run.ti=0}
 if(sel.au=="amb")ambStart(sel.amb);else if(sel.au=="music"&&(cur.bpm||sel.pk))music(run.mix[0].bpm);else if(cur.id=="drive")music(60);
 run.id=setInterval(tick,250);mpKey="";view()}
function ambStart(k){try{ac=new (window.AudioContext||window.webkitAudioContext)();ac.resume();var c=ac;mus=ac.createGain();mus.gain.value=.8;mus.connect(ac.destination);unlock();
 fetch("amb/"+k+".wav").then(function(r){return r.arrayBuffer()}).then(function(b){return new Promise(function(y,n){c.decodeAudioData(b,y,n)})}).then(function(buf){if(c!==ac||!run)return;var s=c.createBufferSource();s.buffer=buf;s.loop=true;s.connect(mus);s.start();run.amb=s}).catch(function(){if(run)run.ambErr=1})}catch(e){}}
function tick(){if(run.paused)return;var dt=.25*speed;run.el+=dt;
 if(run.aud){if(sel.au=="book")run.bp+=dt/60*sel.sp;if(sel.au=="pod")run.pp+=dt/60*sel.sp}
 if(run.slAt&&run.el>=run.slAt){run.slAt=0;run.slDone=true;setAud(false)}
 trk();
 if(HRACT.indexOf(cur.id)>=0)hrStep(dt);
 if(cur.id=="str"){if(run.rest>0)run.rest=Math.max(0,run.rest-dt);updStr();return}
 run.cues.forEach(function(q){if(!q.d&&run.el>=q.t){q.d=1;if(isIv())run.laps.push({name:q.x,k:q.k,t:q.t});if(!q.skip){run.n++;run.cur=q;say(q.x)}}});
 if(run.el>=run.tot)return done();upd()}
function view(){var m=cur.mode;if(cur.id=="str"){renderStr();exIntro(run.ci);return}
 var body='<div class="big" id="tm"></div><div class="pb"><i id="pg"></i></div><div class="tl">'+run.cues.map(function(){return"<i></i>"}).join("")+'</div>'+hrLive();
 if(m=="voice"){$('<div class="voice"><small>Eyes on the road</small><div class="big" id="tm"></div><p>Cues play by voice only.</p><button onclick="pause()" id="pz">Pause</button><button onclick="done()">End</button><div style="height:110px"></div></div>')}
 else $('<div class="bar"><b>'+cur.e+' '+cur.n+(cur.ex?' · '+cur.ex[sel.ex||0][0]:'')+'</b><small id="au"></small></div><div class="'+(m=="dim"?"dim":"")+'">'+body+'<div class="card cue" id="cue"></div>'+stepsHtml()+'<div class="card"><small>Up next</small><div id="nx"></div></div></div><div class="row"><button onclick="pause()" id="pz">Pause</button><button onclick="done()">Finish</button></div><div style="height:110px"></div>');upd()}
function upd(){var r=run,q=r.cur,nx=r.cues.find(function(c){return!c.d&&!c.skip}),e=$id;
 if(!e("tm"))return;e("tm").textContent=fmt(r.open?r.el:r.tot-r.el);if(e("pg"))e("pg").style.width=(r.open?(r.el%1800)/18:r.el/r.tot*100)+"%";
 if(e("au"))e("au").textContent=auLabel()+(r.open?" · until you end":"");
 if(e("cue"))e("cue").innerHTML=q?"<small>"+esc(q.k)+"</small>"+esc(q.x)+"<small style='text-transform:none;color:var(--mut);font-weight:400;margin-top:8px'>"+srcLine(q.s)+"</small>":"<small>Ready</small>Cues will appear here as they are spoken.";
 if(e("nx"))e("nx").textContent=nx?"In "+fmt(nx.t-r.el)+" · "+nx.k:"That was the last tip.";
 document.querySelectorAll(".tl i").forEach(function(d,i){d.className=r.cues[i]&&r.cues[i].d?"d":""});updHr();mpUpd()}
function pause(){run.paused=!run.paused;if(ac)run.paused?ac.suspend():ac.resume();var z=$id("pz");if(z)z.textContent=run.paused?"Resume":"Pause"}
function stop(keep){if(run){clearInterval(run.id);if(!keep){clearInterval(run.mt);clearTimeout(run.fb)}}try{speechSynthesis.cancel()}catch(e){}
 if(keep)return;if(sil)try{sil.pause()}catch(e){}if(ac){try{ac.close()}catch(e){}ac=null;mus=null}}
function duck(on){if(mus&&ac)mus.gain.setTargetAtTime(on?.25:(run&&run.aud===false?0:.9),ac.currentTime,.12)}
function trk(){if(!run.mix)return;var n=run.mix.length,i=run.open?Math.floor(run.el/240)%n:Math.min(n-1,Math.floor(run.el/run.tot*n));if(i!=run.ti){run.ti=i;if(ac&&(cur.bpm||sel.pk)){clearInterval(run.mt);music(run.mix[i].bpm);if(run.aud===false&&mus)mus.gain.value=0}}}
function setAud(v){run.aud=v;if(mus&&ac)mus.gain.setTargetAtTime(v?.9:0,ac.currentTime,.1);mpKey=""}
/* ---- mini player ---- */
var mpOpen=false,mpKey="";
function bkPos(){var b=BK[sel.bk]||BK[0];return Math.max(0,(S.bk[b[0]]||0)+run.bp+run.boff)}
function mpInfo(){var a=sel.au;
 if(a=="music"&&run.mix){var t=run.mix[run.ti],f=run.open?(run.el/240)%1:Math.max(0,Math.min(1,run.el/run.tot*run.mix.length-run.ti));return{i:"🎵",t:t.n,s:t.src+" · "+t.bpm+" BPM · "+t.key,p:f}}
 if(a=="book"){var b=BK[sel.bk]||BK[0],c=chAt(b[3],bkPos());return{i:"📖",t:b[0],s:c?"Chapter "+c[0]+" · "+c[1]+" min in · "+sel.sp+"×":"Finished",p:c?c[1]/b[3][c[0]-1]:1}}
 if(a=="amb"){var m=AMB[sel.amb];return{i:m[1],t:m[0],s:"Ambient · continuous"+(run.ambErr?" (sound failed to load)":""),p:0}}
 if(a=="pod"){var q=POD.find(function(x){return x[2]/sel.sp<=sel.min})||POD[0];return{i:"🎙",t:q[1],s:q[0]+" · "+sel.sp+"×",p:Math.min(1,run.pp/q[2])}}
 return null}
function mpUpd(){var el=$id("mp");if(!el)return;
 if(!run||run.fin||!sel.au||sel.au=="none"){el.style.display="none";if(el.innerHTML)el.innerHTML="";mpKey="";return}
 var info=mpInfo();if(!info){el.style.display="none";return}
 var key=[sel.au,run.ti||0,sel.bk,mpOpen,run.aud,sel.sp,!!run.slAt,run.slDone,run.paused].join("|");
 if(key!=mpKey){mpKey=key;el.style.display="block";el.innerHTML=mpShell(info)}
 var t=$id("mpt"),s=$id("mps"),b=$id("mpb");if(t)t.textContent=info.t;if(s)s.textContent=(run.aud===false?"Paused · ":"")+info.s;if(b)b.style.width=Math.round(info.p*100)+"%"}
function mpShell(i){var a=sel.au,bk=a=="book",ctl=a=="amb"?'<button aria-label="'+(run.aud===false?"Play":"Pause")+' audio" onclick="mpTog()">'+(run.aud===false?"▶":"⏸")+'</button>':a=="music"?'<button aria-label="Previous track" onclick="mpSeek(-1)">⏮</button><button aria-label="'+(run.aud===false?"Play":"Pause")+' audio" onclick="mpTog()">'+(run.aud===false?"▶":"⏸")+'</button><button aria-label="Next track" onclick="mpSeek(1)">⏭</button>':
  '<button aria-label="Back 15 seconds" onclick="mpSeek(-1)">↺15</button><button aria-label="'+(run.aud===false?"Play":"Pause")+' audio" onclick="mpTog()">'+(run.aud===false?"▶":"⏸")+'</button><button aria-label="Forward 15 seconds" onclick="mpSeek(1)">15↻</button>';
 var ex="";if(mpOpen){ex='<div class="row" style="margin-top:8px">'+(a=="book"||a=="pod"?[1,1.25,1.5,2].map(function(v){return'<button class="'+(sel.sp==v?"on":"")+'" onclick="mpSp('+v+')">'+v+'×</button>'}).join(""):"")+'</div><div class="row" style="margin-top:6px"><small style="align-self:center">Sleep</small>'+[0,15,30,45].map(function(m){return'<button class="'+((m==0&&!run.slAt)||(m&&sel.sl==m&&run.slAt)?"on":"")+'" onclick="mpSl('+m+')">'+(m?m+"m":"Off")+'</button>'}).join("")+'</div>'+(run.slDone?'<small>Sleep timer ended: audio stopped.</small>':'')+
  (bk?'<div class="row" style="margin-top:6px"><button onclick="mpBm(this)">🔖 Bookmark here</button></div>'+S.bm.filter(function(x){return x.t==(BK[sel.bk]||BK[0])[0]}).slice(-3).map(function(x){return'<div class="fit" style="cursor:pointer" onclick="mpGo('+x.m+')"><span>🔖 '+x.m+' min in</span><small>jump</small></div>'}).join(""):"")}
 return'<div class="mpc"><div class="mpi" aria-hidden="true">'+i.i+'</div><div style="flex:1;min-width:0;cursor:pointer" onclick="mpOpen=!mpOpen;mpUpd()" role="button" aria-expanded="'+mpOpen+'" aria-label="Player details" tabindex="0"><b id="mpt" class="ell"></b><br><small id="mps" class="ell"></small></div>'+ctl+'</div><div class="pb" style="margin-top:6px"><i id="mpb"></i></div>'+ex}
function mpTog(){setAud(run.aud===false);mpUpd()}
function mpSeek(d){var a=sel.au;
 if(a=="music"&&run.mix&&run.open){run.el=Math.max(0,(Math.floor(run.el/240)+d)*240+.5);trk()}
 else if(a=="music"&&run.mix){var n=run.mix.length,j=Math.max(0,Math.min(n-1,run.ti+(d>0?1:(run.el/run.tot*n-run.ti>.15?0:-1))));run.el=Math.min(run.tot-1,j/n*run.tot+.5);trk()}
 else if(a=="book")run.boff+=d*.25;else if(a=="pod")run.pp=Math.max(0,run.pp+d*.25);mpUpd()}
function mpSp(v){sel.sp=v;mpUpd()}
function mpSl(m){run.slAt=m?run.el+m*60:0;sel.sl=m;run.slDone=false;if(m&&run.aud===false)setAud(true);mpKey="";mpUpd()}
function mpBm(x){var b=BK[sel.bk]||BK[0];S.bm.push({t:b[0],m:Math.round(bkPos())});save();x.textContent="🔖 Saved";mpKey=""}
function mpGo(m){run.boff+=m-bkPos();mpUpd()}
function bookSave(){if(sel.au=="book"){var b=BK[sel.bk]||BK[0],T=b[3].reduce(function(x,y){return x+y},0),p=bkPos();S.bk[b[0]]=p>=T?0:Math.round(p*10)/10}save()}
/* ---- FIT export preview ---- */
var FM=[["sessionId","session.name","lossy"],["startTime","session.start_time","exact"],["endTime","session.timestamp / total_elapsed_time","compatible"],["exerciseId","developer_data.dbpp_exercise_id","extension required"],["exerciseName","lap.name","lossy"],["sets[].reps","lap.total_cycles","compatible"],["sets[].load","lap.total_weight (kg)","compatible"],["sets[].duration","lap.total_timer_time","compatible"],["sets[].rpe","lap.rating","compatible"],["sets[].completed","event.event_type","lossy"]];
function buildFit(){var st=run.t0,f={schemaVersion:"workout-actual/preview",sessionId:"clad-"+st.toString(36),startTime:new Date(st).toISOString(),endTime:new Date(st+run.el*1000).toISOString(),sport:cur.n,exercises:[]};
 if(cur.id=="str"){var by={},ord=[],k=S.unit=="kg"?1:.45359237;run.sets.forEach(function(s){if(!by[s.id]){by[s.id]={exerciseId:s.id,exerciseName:X(s.id).n,sets:[]};ord.push(s.id)}var o={setNumber:by[s.id].sets.length+1,completed:true};if(s.u=="s")o.duration={value:s.r,unit:"s"};else{o.reps=s.r;o.load={value:Math.round(s.w*k*100)/100,unit:"kg"};o.rpe=s.p}by[s.id].sets.push(o)});f.exercises=ord.map(function(i){return by[i]})}
 else if(run.laps.length){f.exercises=[{exerciseId:"clad:"+cur.id,exerciseName:cur.n+" intervals",sets:run.laps.map(function(l,i){var nx=run.laps[i+1];return{setNumber:i+1,completed:true,duration:{value:Math.round(Math.min(run.el,nx?nx.t:run.tot)-l.t),unit:"s"}}})}]}
 else f.exercises=[{exerciseId:"clad:"+cur.id,exerciseName:cur.n,sets:[{setNumber:1,completed:true,duration:{value:Math.round(run.el),unit:"s"}}]}];
 if(run.hrs.length){f.heartRate={avgBpm:Math.round(run.hrs.reduce(function(a,b){return a+b},0)/run.hrs.length),maxBpm:Math.max.apply(null,run.hrs),zoneSeconds:run.zt.map(Math.round),simulated:true}}
 return f}
function fitHtml(f){var rows=[];(f.exercises||[]).forEach(function(e){e.sets.forEach(function(s){rows.push('<div class="fit"><span><b>'+esc(e.exerciseName)+'</b><br><small>lap '+(rows.length+1)+' · '+(s.reps!=null?'total_cycles '+s.reps+' · total_weight '+s.load.value+' kg'+(s.rpe?' · rating '+s.rpe:''):'total_timer_time '+s.duration.value+' s')+'</small></span></div>')})});
 return'<h2>Garmin FIT export (preview)</h2><div class="card"><small>The session as a DB++ workout-actual sidecar, with each field mapped to a FIT Activity message. This prototype shows the mapping; it does not write a binary .fit file.</small>'+
 '<div class="bar" style="margin:8px 0"><small>session.name</small><b>'+esc(f.sessionId)+'</b></div>'+(rows.slice(0,40).join("")||'<small>No sets logged.</small>')+(f.heartRate?'<small>HR avg '+f.heartRate.avgBpm+', max '+f.heartRate.maxBpm+' bpm (simulated). Heart rate is not in the DB++ mapping.</small>':'')+
 '<details style="margin-top:8px"><summary>Field mapping and quality</summary>'+FM.map(function(m){return'<div class="fit"><span><small>'+m[0]+'</small><br>'+m[1]+'</span><small>'+m[2]+'</small></div>'}).join("")+'<small>Source: '+lnk("https://github.com/johnarleyburns/free-exercise-db-plusplus/blob/main/mappings/garmin-fit.json","mappings/garmin-fit.json")+' (draft-reviewed).</small></details>'+
 '<details style="margin-top:8px"><summary>Sidecar JSON</summary><pre id="fj">'+esc(JSON.stringify(f,null,1))+'</pre><button onclick="copyFit(this)">Copy JSON</button></details></div>'}
function copyFit(b){var t=JSON.stringify(S.fit,null,1),ok=function(){b.textContent="Copied"},no=function(){try{var r=document.createRange();r.selectNodeContents($id("fj"));var s=getSelection();s.removeAllRanges();s.addRange(r);b.textContent="Selected: copy it manually"}catch(e){}};
 try{navigator.clipboard.writeText(t).then(ok,no)}catch(e){no()}}
/* ---- finish ---- */
function zoneBars(zt){var tot=zt.reduce(function(a,b){return a+b},0);if(!tot)return'<small>No heart-rate data.</small>';
 return zt.map(function(s,i){return'<div style="margin:6px 0"><div class="bar"><span>'+ZN[i][0]+' '+ZN[i][1]+'</span><b>'+fmt(s)+'</b></div><div class="pb"><i style="width:'+Math.round(s/tot*100)+'%"></i></div></div>'}).join("")}
function done(){var n=run.n,mins=Math.max(1,Math.round(run.el/60)),isS=cur.id=="str",keep=sel.kp&&sel.au=="music"&&!!mus,f=buildFit(),vol=0;
 run.sets.forEach(function(s){vol+=s.w*s.r});stop(keep);run.fin=true;mpUpd();bookSave();
 var hrA=run.hrs.length?Math.round(run.hrs.reduce(function(a,b){return a+b},0)/run.hrs.length):0,hasHr=HRACT.indexOf(cur.id)>=0,h={n:cur.n,id:cur.id,min:mins,cues:n,d:Date.now()};
 h.au=sel.au;h.st=run.t0;if(isS){h.sets=run.sets.length;h.vol=Math.round(vol);var xb={},xo=[];run.sets.forEach(function(q){if(q.u=="s")return;if(!xb[q.id]){xb[q.id]=[];xo.push(q.id)}xb[q.id].push([q.w,q.r,q.p])});h.ex=xo.map(function(i){return{id:i,s:xb[i]}})}if(hasHr){h.zt=run.zt.map(Math.round);h.hr=hrA}
 var bb=badgeKeys();S.hist.push(h);LH=h;S.hist=S.hist.slice(-200);S.fit=f;
 if(isS&&run.sets.length)S.lp=PL.items.filter(function(it){return it.done.length}).map(function(it){return{id:it.id,sets:it.done.length,reps:it.reps,rs:it.rs,u:it.u,rest:it.rest}});save();
 var nb=badgeKeys().filter(function(k){return bb.indexOf(k)<0});
 doneRender({f:f,isS:isS,hasHr:hasHr,line:mins+' min · '+(isS?run.sets.length+' sets · volume '+Math.round(vol)+' '+S.unit+'-reps':n+' of '+cur.cues.length+' tips heard')+stp()+(hasHr&&hrA?' · avg '+hrA+' bpm (simulated)':''),
  awards:nb.length?'<div class="card"><b>🏅 New award'+(nb.length>1?'s':'')+'</b>'+nb.map(function(k){return'<div class="fit"><span>'+esc(badgeLabel(k))+'</span></div>'}).join("")+'</div>':'',
  keep:keep?'<div class="card"><small>Keep Playing</small><div class="bar"><span>♪ Music continues</span><button onclick="stop();this.closest(\'.card\').remove()">Stop</button></div></div>':''})}
var LH=null;
function saveNote(b){var t=$id("nt").value.trim();if(LH){if(t)LH.note=t;else delete LH.note;save();b.textContent="Saved"}}
/* ---- progress & registry ---- */
function regHtml(){var rs=PR.filter(function(p){return p.s}).map(function(p){var m=/doi (\S+)/.exec(p.s[1]);return'<div class="fit"><span>'+(m?lnk("https://doi.org/"+m[1],p.n+" · "+p.s[0]):esc(p.n+" · "+p.s[0]))+'<br><small>'+esc(p.s[1])+'</small></span></div>'}).join("");
 return'<h2>Registry &amp; citations</h2><div class="card"><div class="fit"><span>'+lnk(CIT_URL,"Cladiron CITATIONS.md")+'<br><small>73 cited papers behind the workout app’s coaching</small></span></div><div class="fit"><span>'+lnk(REG_URL,"Citation.swift registry")+'<br><small>Typed citation records used in the app</small></span></div><div class="fit"><span>'+lnk(METH_URL,"DB++ methodology")+'<br><small>How muscle roles and set credits are assigned</small></span></div><div class="fit"><span>'+lnk(SCH_URL,"Schoenfeld et al., 2021")+'<br><small>Rep ranges and hypertrophy</small></span></div></div><h2>HIIT protocol sources</h2><div class="card">'+rs+'</div>'}
