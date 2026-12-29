/* ===== Ponumika V5 · v7: per-activity playlists and resume, boxing rounds, activity sounds ===== */
S.ap=S.ap||{};S.pa=S.pa||{};S.bx=S.bx||{r:"pro",rt:180,rs:60};
if(S.last&&S.last.id=="house")S.last={};
var _hid7=hid;hid=function(h){var i=_hid7(h);return i=="house"?"clean":i};

/* ---- default playlist for every activity ---- */
var DPL={};function dplReady(){if(!dplReady.d&&AUD.dpl&&AUD.music.length){dplReady.d=1;if(AUD.dpl&&AUD.dpl.stairs&&!AUD.dpl.dance)AUD.dpl.dance=AUD.dpl.stairs;DPL=AUD.dpl;PLR.splice(0,2);Object.keys(DPN).forEach(function(k){if(k!="study"&&DPL[k])PLR.push([DPN[k],DPL[k]])})}}
var DPN={str:"Strength · Electronic",run:"Running · High tempo",walk:"Walking · Easy stride",cyc:"Cycling · Drive",row:"Rowing · Primal drive",ell:"Elliptical · Light electronic",stairs:"Stairs · Disco energy",dance:"Dance · Disco energy",box:"Boxing · Rock",
 yoga:"Yoga · Handpan and Indian-flavoured",clean:"Cleaning · Funk",laundry:"Laundry · Reggae and ska",yard:"Yard work · Happy rock",cook:"Cooking · Jazz and Osaka",study:"Deep Focus",
 read:"Reading · Calm",tasks:"Tasks · Light focus",med:"Meditation · Gentle",sleep:"Sleep · Soft",drive:"Driving · Easy"};
var _bm7=buildMix;buildMix=function(){dplReady();if(!(sel.pk&&sel.pk.ids)&&DPL[cur.id]){var L=DPL[cur.id].map(mTr).filter(Boolean);if(L.length)return L}return _bm7()};
var _av7=audVal;audVal=function(){dplReady();if(sel.au=="music"&&!sel.pk&&DPN[cur.id])return esc(DPN[cur.id]);return _av7()};
var WHY={exercise:["Music matched to the effort can improve exercise performance and mood (meta-analysis).","xt"],calm:["Calm music has been linked to lower stress in a meta-analysis of music interventions.","xz"],sleep:["Listening to music before sleep helped some adults with insomnia in a Cochrane review.","xp"],
 focus:["A meta-analysis found only small effects of background music on adults, with some negative effects on reading. If it distracts you, turn it off.","xk"],mood:["No study sits behind these picks. They were chosen for mood and tempo.",null]};
var WHYA={str:"exercise",run:"exercise",walk:"exercise",cyc:"exercise",row:"exercise",ell:"exercise",stairs:"exercise",box:"exercise",dance:"exercise",yard:"exercise",yoga:"calm",med:"calm",sleep:"sleep",study:"focus",read:"focus",tasks:"focus",cook:"mood",clean:"mood",laundry:"mood",drive:"mood"};
function whyNote(){var w=WHY[WHYA[cur.id]];if(!w)return"";return'<small class="gf" style="display:block;margin-top:10px">'+esc(w[0])+'<br>'+srcLine(w[1]?SRC[w[1]]:null)+'</small>'}
var _mp7=musPanel;musPanel=function(){dplReady();return whyNote()+_mp7()};

/* ---- remember the position per activity ---- */
var _raSave7=raSave;raSave=function(){_raSave7();if(!RQ||RQ.preview||!RA||!cur||RA.currentTime<1)return;
 if(RQ.kind=="music")S.ap[cur.id+"m"]={tid:RQ.list[RQ.i].id,t:Math.round(RA.currentTime)};
 else if(RQ.kind=="book")S.ap[cur.id+"b"]={bid:RQ.list[0].id,t:Math.round(RA.currentTime)};save()};
function raTime(){var n=Date.now();if(RQ&&!RQ.preview&&n-raLast>5000){raLast=n;raSave()}}
var _pz7=pause;pause=function(){_pz7();raSave()};
var _is7=initSel;initSel=function(id,l){var o=_is7(id,l),p=S.pa[id];l=l||{};if(p)["au","bid","pk","amb","sp"].forEach(function(k){if(l[k]==null&&p[k]!=null)o[k]=p[k]});return o};
function afterGo(){if(!run)return;S.pa[cur.id]={au:sel.au,bid:sel.bid,pk:sel.pk||null,amb:sel.amb,sp:sel.sp};save();
 if(RQ&&!RQ.preview&&RQ.kind=="music"){if(!sel.pk)RQ.label=DPN[cur.id]||RQ.label;var s=S.ap[cur.id+"m"];if(s){var i=RQ.list.findIndex(function(t){return t.id==s.tid});if(i>=0&&(i>0||s.t>1))raLoad(i,s.t)}}
 if(RQ&&!RQ.preview&&RQ.kind=="book"){var b=S.ap[cur.id+"b"];if(b&&b.bid==RQ.list[0].id&&b.t>1)raLoad(0,b.t)}
 sfxCtx();var m=SFXMAP[cur.id];if(cur.id!="box")sfx(m)}

/* ---- sounds suited to each activity ---- */
var SFXC=null,SFXB={},SFXMAP={str:"beep",run:"tick",walk:"tick",cyc:"tick",row:"tick",swim:"tick",ell:"tick",stairs:"tick",dance:"tick",box:null,yoga:"gong",clean:"ding",laundry:"buzz",yard:"ding",drive:null,study:"chime",read:"chime",tasks:"chime",med:null,cook:"ding",sleep:null};
function sfxCtx(){try{if(!SFXC||SFXC.state=="closed")SFXC=new (window.AudioContext||window.webkitAudioContext)();if(SFXC.state=="suspended")SFXC.resume();return SFXC}catch(e){return null}}
function sfxLoad(n){var c=sfxCtx();if(!c||SFXB[n]!==undefined)return;SFXB[n]=0;fetch("aud/"+n+".mp3").then(function(r){return r.arrayBuffer()}).then(function(b){return new Promise(function(y,z){c.decodeAudioData(b,y,z)})}).then(function(buf){SFXB[n]=buf}).catch(function(){SFXB[n]=0})}
function sfxT(f,t0,d,type,v){var c=SFXC,o=c.createOscillator(),g=c.createGain();o.type=type||"sine";o.frequency.value=f;g.gain.setValueAtTime(0,t0);g.gain.linearRampToValueAtTime(v,t0+.008);g.gain.exponentialRampToValueAtTime(.0005,t0+d);o.connect(g);g.connect(c.destination);o.start(t0);o.stop(t0+d+.05)}
function sfxBuf(n){var b=SFXB[n];if(!b||typeof b!="object")return false;var c=SFXC,s=c.createBufferSource();s.buffer=b;s.connect(c.destination);s.start();return true}
function sfx(n){if(S.sfx===false||!n)return;var c=sfxCtx();if(!c)return;var t=c.currentTime+.02;
 if(n=="bell3"||n=="bell1"){if(sfxBuf(n=="bell3"?"bell":"bell1"))return;[880,1760,2640].forEach(function(h,i){sfxT(h,t,1.6,"sine",.3/(i+1))});if(n=="bell3"){sfxT(880,t+.5,1.2,"sine",.25);sfxT(880,t+1,1.2,"sine",.25)}return}
 if(n=="clack"){[0,.16].forEach(function(d){var len=Math.floor(c.sampleRate*.05),buf=c.createBuffer(1,len,c.sampleRate),a=buf.getChannelData(0);for(var i=0;i<len;i++)a[i]=(Math.random()*2-1)*Math.pow(1-i/len,3);var s=c.createBufferSource(),f=c.createBiquadFilter(),g=c.createGain();f.type="bandpass";f.frequency.value=1800;g.gain.value=1.4;s.buffer=buf;s.connect(f);f.connect(g);g.connect(c.destination);s.start(t+d)});return}
 if(n=="gong"){[[98,.5,5],[147,.3,4],[196.5,.2,3.5],[262,.12,3]].forEach(function(p){sfxT(p[0],t,p[2],"sine",p[1])});return}
 if(n=="beep"){sfxT(1000,t,.16,"square",.18);return}
 if(n=="tick"){sfxT(1300,t,.07,"sine",.4);sfxT(1300,t+.14,.07,"sine",.4);return}
 if(n=="ding"){sfxT(1568,t,.9,"triangle",.4);sfxT(3136,t,.5,"sine",.1);return}
 if(n=="buzz"){[0,.3,.6].forEach(function(d){sfxT(440,t+d,.2,"square",.16)});return}
 if(n=="chime"){[660,880,1100].forEach(function(f,i){sfxT(f,t+i*.18,.9,"sine",.3)});return}}
var SFXN=[["bell3","🥊","Boxing bell (recording)"],["clack","🥊","Boxing 10-second clapper"],["gong","🧘","Yoga gong"],["beep","🏋️","Strength beep"],["tick","🏃","Cardio tick"],["ding","🍳","Cooking, cleaning and yard ding"],["buzz","🧺","Laundry buzzer"],["chime","📚","Study and reading chime"]];
function sfxTest(n){sfxLoad("bell");sfxLoad("bell1");setTimeout(function(){sfx(n)},n=="bell3"?400:0)}
function sfxToggle(){S.sfx=S.sfx===false;save();draw()}
var _say7=say;say=function(t){if(cur&&cur.id=="box"){setTimeout(function(){if(run&&voiceOn())_say7(t)},1700);return}
 var m=cur&&SFXMAP[cur.id];if(m&&cur.id!="yoga"&&String(t).indexOf("🔔")!=0)sfx(m);if(voiceOn()||String(t).indexOf("🔔")==0)_say7(t)};
var _done7=done;done=function(){var id=cur&&cur.id,m=id&&SFXMAP[id];_done7();if(id=="box")sfx("bell3");else if(m)sfx(m)};
var _sp7=settingsPage;settingsPage=function(){_sp7();var a=$id("app");if(!a)return;a.insertAdjacentHTML("beforeend",grp("Activity sounds",[li("🔊","Cue sounds",null,S.sfx===false?"Off":"On","sfxToggle()")].concat(SFXN.map(function(s){return li(s[1],s[2],null,"Play","sfxTest('"+s[0]+"')")})),"Each activity has its own sound: a boxing bell, a gong for yoga, a beep for strength, a tick for cardio, a ding for cooking and chores, a buzzer for laundry and a chime for focus work.")+'<div style="height:90px"></div>')};
var _ab7=aboutPage;aboutPage=function(){_ab7();var a=$id("app");if(!a)return;var seen={},ev=Object.keys(SRC).map(function(k){return SRC[k]}).filter(function(s){if(!s[2]||seen[s[2]])return false;seen[s[2]]=1;return true});
 a.insertAdjacentHTML("beforeend",grp("Evidence behind the tips",ev.map(function(s){return'<a class="li" href="'+esc(s[2])+'" target="_blank" rel="noopener"><span class="ltx"><span class="lt">'+esc(s[0])+'</span><small>'+esc(s[1]==="web"?"official page":s[1])+'</small></span><span class="chv" aria-hidden="true">↗</span></a>'}),"Tips marked “No source yet” are general guidance. Ponumika does not claim a study for them.")+
 grp("Music and sound credits",[
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Jamendo artists</span><small>Most activity playlists are Creative Commons tracks from Jamendo. Each track lists its artist and licence in the Music list.</small></span></div>',
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">78 rpm and Musopen recordings</span><small>Pre-1926 78 rpm records and Musopen recordings, public domain, via the Internet Archive.</small></span></div>',
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Kevin MacLeod (incompetech.com)</span><small>CC BY 4.0: Off to Osaka, Gymnopédie No. 1, Canon in D.</small></span></div>',
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Boxing bell recording</span><small>Wikimedia Commons “Dingdingding.wav”, CC0.</small></span></div>',
  '<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Classical recordings and audiobooks</span><small>Public-domain recordings (Musopen, Internet Archive) and LibriVox volunteers.</small></span></div>'])+'<div style="height:90px"></div>')};

/* ---- boxing ---- */
var BXS=[{k:"rope",n:"Jump rope",e:"➰",f:["Easy bounce: light hops on the balls of your feet, wrists turning the rope.","Speed up: quick small hops, relaxed shoulders.","Switch steps: alternate feet like jogging in place.","Boxer skip: stay light and keep the rope close to the floor."]},
 {k:"shadow",n:"Shadow boxing",e:"👤",f:["Jab only. Snap it out and back to your chin.","Jab, cross. Turn your hips with the cross.","Jab, cross, hook. Keep your back hand guarding your chin.","Add head movement: slip left and right between combinations.","Free round: move, mix punches and stay balanced."]},
 {k:"heavy",n:"Heavy bag",e:"🥊",f:["Jab and cross with full hip rotation.","Jab, cross, lead hook.","Body shots: bend your knees and hook to the body.","Move around the bag, then punch. Never plant flat-footed.","Power round: fewer, harder punches, back to guard every time.","Speed round: quick light combinations.","Jab, cross, hook, cross.","Finish strong: steady pace, hands up."]},
 {k:"speed",n:"Speed bag",e:"🎯",f:["Find the rhythm: front, back, back. Keep your elbows up.","Smooth circles with loose shoulders."]},
 {k:"abs",n:"Ab work",e:"💪",f:["Crunches or sit-ups at a steady pace. Breathe out as you rise.","Plank hold, then leg raises with your lower back pressed down."]}];
var BXR=[{id:"pro",n:"Pro Workout",s:[4,4,8,2,2]},{id:"semi",n:"Semi-Pro Workout",s:[2,2,4,1,1]}];
function bxR(){return BXR.find(function(r){return r.id==S.bx.r})||BXR[0]}
function bxRounds(r){return r.s.reduce(function(a,b){return a+b},0)}
function bxMinOf(r){var n=bxRounds(r);return Math.round((n*S.bx.rt+(n-1)*S.bx.rs)/60)}
function bxSteps(){var r=bxR(),N=bxRounds(r),out=[],t=0,g=0;
 r.s.forEach(function(cnt,si){for(var k=0;k<cnt;k++){g++;var S0=BXS[si];out.push({type:"work",t0:t,dur:S.bx.rt,si:si,n:S0.n,rd:k+1,rds:cnt,g:g,G:N,f:S0.f[k%S0.f.length]});t+=S.bx.rt;
  if(g<N){var nx=k+1<cnt?{n:S0.n,rd:k+2,rds:cnt}:{n:BXS[si+1].n,rd:1,rds:r.s[si+1]};out.push({type:"rest",t0:t,dur:S.bx.rs,si:si,n:"Rest",nx:nx,g:g,G:N});t+=S.bx.rs}}});
 return out}
function bxCues(st){return st.map(function(s){return{t:s.t0,k:"round",x:s.type=="work"?s.n+", round "+s.g+" of "+s.G+". "+s.f:"Rest. Next up: "+s.nx.n+", round "+s.nx.rd+" of "+s.nx.rds+".",s:null,skip:false,d:0}})}
function boxGo(g0){var st=bxSteps();sel.open=false;sel.min=Math.max(1,bxMinOf(bxR()));sfxCtx();sfxLoad("bell");sfxLoad("bell1");g0();if(!run)return;var l=st[st.length-1];run.tot=l.t0+l.dur;run.bs=st;run.cues=bxCues(st);run.bi=-1;run.b10={};afterGo();view()}
var _go7=go;go=function(){if(cur.id=="box")return boxGo(_go7);_go7();afterGo()};
function bView(){PAGE="run";noTb();$('<div class="nav"><span class="nl"><button class="ib" aria-label="Back (pauses)" onclick="backRun()">‹</button></span><b class="nt2">'+cur.e+' '+esc(cur.n)+'</b><span class="nr"><span class="big sm" id="tm" style="margin:0;font-size:18px"></span></span></div><div class="pb"><i id="pg"></i></div><div class="card" style="padding:14px;text-align:center"><small id="bsec"></small><div style="font-size:20px;margin-top:4px" id="bst"></div><div class="big" id="bhd" style="font-size:72px;line-height:1.1"></div><small id="bov"></small></div><div class="card" id="cue" style="font-size:15px;line-height:1.45"></div><h3 class="gh">Up next</h3><div class="list" id="bnx"></div><div class="row" style="margin-top:14px"><button onclick="bSkip(-1)">‹ Back</button><button onclick="pause()" id="pz">'+(run.paused?"Resume":"Pause")+'</button><button onclick="bSkip(1)">Next ›</button></div><div class="row"><button onclick="done()">Finish</button></div><div style="height:130px"></div>');run.bi=-1;bUpd()}
function bUpd(){var r=run,st=r.bs,e=$id;if(!st||!e("bhd"))return;var i=0;while(i<st.length-1&&r.el>=st[i+1].t0)i++;var s=st[i];
 if(i!=r.bi){r.bi=i;var w=s.type=="work";e("bsec").textContent=w?s.n.toUpperCase()+" · ROUND "+s.rd+" OF "+s.rds:"REST";e("bst").innerHTML=w?'<b style="color:var(--warm)">Work</b>':'<b style="color:var(--mut)">Rest · next: '+esc(s.nx.n)+'</b>';
  e("cue").textContent=w?s.f:"Breathe, shake out your hands and sip some water. Next: "+s.nx.n+", round "+s.nx.rd+" of "+s.nx.rds+".";
  e("bnx").innerHTML=st.slice(i+1,i+3).map(function(n){return'<div class="li"><span class="ltx"><span class="lt">'+esc(n.type=="work"?n.n+" · round "+n.rd+" of "+n.rds:"Rest")+'</span><small>'+fmt(n.dur)+'</small></span></div>'}).join("")||'<div class="li"><span class="ltx"><small>Last round</small></span></div>';
  sfx(w?"bell3":"bell1")}
 var left=Math.max(0,s.t0+s.dur-r.el);e("bhd").textContent=fmt(left);e("bov").textContent="Round "+s.g+" of "+s.G+" overall";e("tm").textContent=fmt(r.tot-r.el);e("pg").style.width=Math.min(100,r.el/r.tot*100)+"%";
 if(s.type=="work"&&left<=10&&left>0&&s.dur>=30&&!r.b10[i]){r.b10[i]=1;sfx("clack")}mpUpd()}
function bSkip(d){var st=run.bs,i=Math.max(0,run.bi+d);if(i>=st.length)return done();if(d<0&&run.el-st[run.bi].t0>3)i=run.bi;run.el=st[i].t0;run.cues.forEach(function(q){q.d=q.t<run.el?1:0});bUpd()}
var _view7=view;view=function(){if(cur.id=="box"&&run&&run.bs){bView();return}_view7()};
var _upd7=upd;upd=function(){if(cur.id=="box"&&run&&run.bs){bUpd();return}_upd7()};
function bxInfo(id){var r=BXR.find(function(x){return x.id==id}),n=bxRounds(r);return n+" rounds · "+Math.round((n*S.bx.rt+(n-1)*S.bx.rs)/60)+" min · "+r.s.join("/")}
function mmLabel(s){return s>=60?s/60+" min":s+" sec"}
function boxBody(){var r=bxR();
 return grp("Workout",[li("🥊","Routine",esc(bxInfo(r.id)),esc(r.n),"bxSheet('r')"),li("⏱","Round time",null,mmLabel(S.bx.rt),"bxSheet('t')"),li("⏸","Rest between rounds",null,mmLabel(S.bx.rs),"bxSheet('s')")],"The round counts of Pro Workout and Semi-Pro Workout are the structure you set. The drills inside each round are standard gym practice, not from a trial.")+
 grp("Sections",BXS.map(function(s,i){return'<div class="li" style="cursor:default"><span class="lic" aria-hidden="true">'+s.e+'</span><span class="ltx"><span class="lt">'+esc(s.n)+'</span><small>'+r.s[i]+(r.s[i]==1?" round":" rounds")+'</small></span></div>'}))}
function bxSheet(k){var h,o;
 if(k=="r"){h="Routine";o=BXR.map(function(r){return opt(esc(r.n),S.bx.r==r.id,"bxSet('r','"+r.id+"')",esc(bxInfo(r.id)))})}
 else if(k=="t"){h="Round time";o=[120,180].map(function(v){return opt(v/60+" minutes",S.bx.rt==v,"bxSet('t',"+v+")",v==180?"Standard pro round (default)":"Shorter rounds")})}
 else{h="Rest between rounds";o=[30,60].map(function(v){return opt(v==60?"1 minute":"30 seconds",S.bx.rs==v,"bxSet('s',"+v+")",v==60?"Default":"Shorter rest, harder conditioning")})}
 sheet(shHead(h)+'<div class="list" role="radiogroup">'+o.join("")+'</div>',function(){bxSheet(k)})}
function bxSet(k,v){if(k=="r")S.bx.r=v;if(k=="t")S.bx.rt=v;if(k=="s")S.bx.rs=v;save();closeSheet();draw()}
