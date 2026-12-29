/* ===== Ponumika V5 · real audio: bundled music and audiobook excerpts, podcast finder ===== */
var RA=null,RQ=null,ENG={str:3,run:3,cyc:3,row:3,ell:3,stairs:3,box:3,dance:3,swim:3,walk:2,clean:2,laundry:2,yard:2,cook:2,drive:2,tasks:2,study:1,read:1,yoga:1,med:1,sleep:1};
function mTr(id){return AUD.music.find(function(t){return t.id==id})}
function bkOf(id){return AUD.books.find(function(b){return b.id==id})||AUD.books[0]}
function mmss(s){s=Math.max(0,Math.round(s));return Math.floor(s/60)+":"+("0"+s%60).slice(-2)}
function raEl(){if(!RA){RA=new Audio();RA.preload="auto";RA.addEventListener("ended",raEnded);RA.addEventListener("timeupdate",raTime);RA.addEventListener("error",function(){if(RQ){RQ.err=1;mpKey=""}})}return RA}
function raLoad(i,at){var a=raEl(),it=RQ.list[i];RQ.i=i;RQ.err=0;if(run)run.ti=i;a.src=it.f;a.playbackRate=RQ.kind=="book"?(sel.sp||1):1;a.volume=1;
 if(at>1)a.addEventListener("loadedmetadata",function f(){a.removeEventListener("loadedmetadata",f);try{a.currentTime=Math.min(at,(a.duration||at)-1)}catch(e){}});
 var p=a.play();if(p&&p.catch)p.catch(function(){RQ&&(RQ.blocked=1);mpKey=""});mpKey=""}
function raPlay(list,i,kind,label,at,preview){if(!list||!list.length)return;RQ={kind:kind,list:list,i:i||0,label:label||"",preview:!!preview};raLoad(RQ.i,at||0)}
function raEnded(){if(!RQ)return;if(RQ.kind=="book"){RQ.done=1;mpKey="";return}if(RQ.i<RQ.list.length-1)raLoad(RQ.i+1);else if(!RQ.preview)raLoad(0);else{RQ=null;if($id("app")&&PAGE=="setup")draw()}}
function raSave(){if(RQ&&RQ.kind=="book"&&RA&&RA.currentTime>1){S.bk[RQ.list[RQ.i].id]=Math.round(RA.currentTime);save()}}
var raLast=0;function raTime(){var n=Date.now();if(RQ&&RQ.kind=="book"&&n-raLast>5000){raLast=n;raSave()}}
function raStop(){raSave();if(RA){try{RA.pause();RA.removeAttribute("src");RA.load()}catch(e){}}RQ=null}
function raNext(d){if(!RQ||RQ.kind!="music")return;if(d<0&&RA.currentTime>4){RA.currentTime=0;return}var n=RQ.list.length;raLoad((RQ.i+d+n)%n)}
/* hooks into the engine */
music=function(){};trk=function(){};
var _stop=stop;stop=function(k){_stop(k);if(!k)raStop()};
var _pause=pause;pause=function(){_pause();if(RA&&RQ){if(run.paused)RA.pause();else if(run.aud!==false)RA.play().catch(function(){})}};
var _setAud=setAud;setAud=function(v){_setAud(v);if(RA&&RQ){if(v)RA.play().catch(function(){});else RA.pause()}};
var _duck=duck;duck=function(on){_duck(on);if(RA)try{RA.volume=on?.3:1}catch(e){}};
var _buildMix=buildMix;
buildMix=function(){var all=AUD.music;if(sel.pk&&sel.pk.ids)return sel.pk.ids.map(mTr).filter(Boolean);var e=ENG[cur.id]||2,L=all.filter(function(t){return t.en==e});if(L.length<3)L=L.concat(all.filter(function(t){return Math.abs(t.en-e)==1}));
 var h=0;for(var i=0;i<cur.id.length;i++)h+=cur.id.charCodeAt(i);return L.map(function(t,i){return L[(i+h)%L.length]}).filter(function(t,i,a){return a.indexOf(t)==i})};
var _go2=go;go=function(){_go2();if(!run)return;if(sel.au=="music"&&run.mix&&run.mix.length)raPlay(run.mix,0,"music",sel.pk?sel.pk.n:"Auto mix");
 else if(sel.au=="book"){var b=bkOf(sel.bid);raPlay([b],0,"book",b.t,S.bk[b.id]||0)}mpKey="";mpUpd()};
/* mini player */
var _mpInfo=mpInfo;
mpInfo=function(){var a=sel.au;
 if(a=="music"&&RQ&&RQ.kind=="music"){var t=RQ.list[RQ.i],d=RA&&RA.duration||t.d;return{i:"🎵",t:t.t,s:t.a+" · "+t.lic+(RQ.err?" · failed to load":"")+(RQ.blocked?" · tap play":""),p:d?Math.min(1,(RA.currentTime||0)/d):0}}
 if(a=="book"&&RQ&&RQ.kind=="book"){var b=RQ.list[0],d2=RA&&RA.duration||b.d;return{i:"📖",t:b.t,s:b.a+" · "+mmss(RA?RA.currentTime:0)+" / "+mmss(d2)+" · "+sel.sp+"×"+(RQ.done?" · excerpt ended":"")+(RQ.err?" · failed to load":""),p:d2?Math.min(1,(RA.currentTime||0)/d2):0}}
 if(a=="pod"){var p=AUD.pods.find(function(x){return x.id==sel.pod});return p?{i:"🎙",t:p.t,s:p.a+" · opens in Apple Podcasts",p:0}:{i:"🎙",t:"Podcast",s:"Pick a show in Audio",p:0}}
 return _mpInfo()};
mpShell=function(i){var a=sel.au,bk=a=="book",pa=run.aud===false||run.paused,tg='<button aria-label="'+(run.aud===false?"Play":"Pause")+' audio" onclick="mpTog()">'+(run.aud===false?"▶":"⏸")+'</button>',
 ctl=a=="amb"?tg:a=="music"?'<button aria-label="Previous track" onclick="mpSeek(-1)">⏮</button>'+tg+'<button aria-label="Next track" onclick="mpSeek(1)">⏭</button>':a=="book"?'<button aria-label="Back 15 seconds" onclick="mpSeek(-1)">↺15</button>'+tg+'<button aria-label="Forward 15 seconds" onclick="mpSeek(1)">15↻</button>':'';
 var p=a=="pod"?AUD.pods.find(function(x){return x.id==sel.pod}):null;if(p)ctl='<a class="btn" href="'+esc(p.u)+'" target="_blank" rel="noopener">Open ↗</a>';
 var ex="";if(mpOpen){ex=(bk?'<div class="row" style="margin-top:8px">'+[1,1.25,1.5,2].map(function(v){return'<button class="'+(sel.sp==v?"on":"")+'" onclick="mpSp('+v+')">'+v+'×</button>'}).join("")+'</div>':"")+'<div class="row" style="margin-top:6px"><small style="align-self:center">Sleep</small>'+[0,15,30,45].map(function(m){return'<button class="'+((m==0&&!run.slAt)||(m&&sel.sl==m&&run.slAt)?"on":"")+'" onclick="mpSl('+m+')">'+(m?m+"m":"Off")+'</button>'}).join("")+'</div>'+(run.slDone?'<small>Sleep timer ended: audio stopped.</small>':'')+
  (bk?'<div class="row" style="margin-top:6px"><button onclick="mpBm(this)">🔖 Bookmark here</button></div>'+S.bm.filter(function(x){return x.t==(RQ&&RQ.list[0].id)}).slice(-3).map(function(x){return'<div class="fit" style="cursor:pointer" onclick="mpGo('+x.m+')"><span>🔖 '+mmss(x.m)+'</span><small>jump</small></div>'}).join(""):"")}
 return'<div class="mpc"><div class="mpi" aria-hidden="true">'+i.i+'</div><div style="flex:1;min-width:0;cursor:pointer" onclick="mpOpen=!mpOpen;mpUpd()" role="button" aria-expanded="'+mpOpen+'" aria-label="Player details" tabindex="0"><b id="mpt" class="ell"></b><br><small id="mps" class="ell"></small></div>'+ctl+'</div><div class="pb" style="margin-top:6px"><i id="mpb"></i></div>'+ex};
mpSeek=function(d){var a=sel.au;if(a=="music")raNext(d);else if(a=="book"&&RA){RA.currentTime=Math.max(0,Math.min((RA.duration||1e9)-1,RA.currentTime+d*15))}mpUpd()};
mpSp=function(v){sel.sp=v;if(RA&&RQ&&RQ.kind=="book")RA.playbackRate=v;mpKey="";mpUpd()};
mpBm=function(x){if(!RQ||RQ.kind!="book")return;S.bm.push({t:RQ.list[0].id,m:Math.round(RA.currentTime)});save();x.textContent="🔖 Saved";mpKey=""};
mpGo=function(m){if(RA){RA.currentTime=m}mpUpd()};
/* audio sheet panels */
var _audioPanel=audioPanel,PLR=[["Gym Floor",["action","chase","faster","heroic"]],["Steady Run",["chase","osaka","faster","action"]],["Deep Focus",["bach1","bach3","bach5","gym1"]],["Easy Evening",["gym1","canon","mazurka","osaka"]]];
audioPanel=function(){var a=sel.au;return a=="music"?musPanel():a=="book"?bookPanel():a=="pod"?podPanel():_audioPanel()};
audVal=function(){var a=sel.au;return a=="music"?(sel.pk?esc(sel.pk.n):"Auto mix"):a=="amb"?AMB[sel.amb][0]:a=="book"?esc(bkOf(sel.bid).t):a=="pod"?(function(){var p=AUD.pods.find(function(x){return x.id==sel.pod});return p?esc(p.t):"Podcast"})():"Cues only"};
function prevBar(){return RQ&&RQ.preview?'<div class="card" style="margin:10px 0"><div class="bar"><span>▶ <b>'+esc(RQ.list[RQ.i].t)+'</b><br><small>Previewing'+(RQ.kind=="book"?" excerpt":"")+'</small></span><button onclick="raStop();draw()">⏹ Stop</button></div></div>':""}
function musFind(){var q=(sel.mq||"").toLowerCase().trim(),t=sel.mt||"all",out=[],m=function(s){return!q||s.toLowerCase().indexOf(q)>=0},T=AUD.music;
 if(t=="all"||t=="playlist")PLR.forEach(function(p){if(m(p[0]))out.push({k:"playlist",n:p[0],sub:p[1].length+" tracks",ids:p[1]})});
 if(t=="all"||t=="album"){var al={};T.forEach(function(x){(al[x.al]=al[x.al]||[]).push(x)});Object.keys(al).forEach(function(k){if(m(k+" "+al[k][0].a))out.push({k:"album",n:k,sub:al[k].length+" tracks · "+al[k][0].a.split(" · ").pop(),ids:al[k].map(function(x){return x.id})})})}
 if(t=="all"||t=="track")T.forEach(function(x){if(m(x.t+" "+x.a+" "+x.al))out.push({k:"track",n:x.t,sub:x.a+" · "+mmss(x.d),ids:[x.id]})});return out}
function musList(){var el=$id("msr");if(!el)return;MR=musFind();el.innerHTML=MR.length?'<div class="list">'+MR.map(function(r,i){var on=RQ&&RQ.preview&&RQ.label=="m"+r.k+r.n;return'<div class="li" style="cursor:default"><button style="flex:1;text-align:left;background:none;border:0;padding:0;color:inherit;font:inherit" onclick="musPick('+i+')"><span class="lt">'+esc(r.n)+' <small>'+KL[r.k]+'</small></span><br><small>'+esc(r.sub)+'</small></button><button aria-label="'+(on?"Stop":"Preview")+' '+esc(r.n)+'" onclick="musPrev('+i+')">'+(on?"⏹":"▶")+'</button></div>'}).join("")+'</div>':'<small>No matches in the sample catalog.</small>'}
function musPrev(i){var r=MR[i],on=RQ&&RQ.preview&&RQ.label=="m"+r.k+r.n;if(on){raStop()}else{raPlay(r.ids.map(mTr),0,"music","m"+r.k+r.n,0,true)}draw()}
function musPick(i){sel.pk=MR[i];draw()}
function musPanel(){var types=[["all","All"],["track","Tracks"],["album","Albums"],["playlist","Playlists"]];
 return'<div class="card"><small>Music · bundled public-domain and Creative Commons tracks (Musopen, Kevin MacLeod, Kimiko Ishizaka via archive.org)</small><input type="search" placeholder="Search tracks, albums, playlists" value="'+esc(sel.mq)+'" oninput="musQ(this.value)" aria-label="Search music" style="margin:8px 0"><div class="row">'+types.map(function(t){return'<button class="'+((sel.mt||"all")==t[0]?"on":"")+'" onclick="sel.mt=\''+t[0]+'\';draw()">'+t[1]+'</button>'}).join("")+'</div></div>'+prevBar()+'<div id="msr" style="margin-top:10px"></div>'+
 (sel.pk?'<div class="card" style="margin-top:10px"><small>Your pick</small><div class="bar"><span><b>'+esc(sel.pk.n)+'</b> <small>'+KL[sel.pk.k]+'</small></span><button onclick="sel.pk=null;draw()">Clear</button></div></div>':'<small class="gf">No pick: Ponumika plays an auto mix matched to the activity’s energy.</small>')}
/* audiobooks */
function bkFind(){var q=(sel.bq||"").toLowerCase().trim();return AUD.books.filter(function(b){return!q||(b.t+" "+b.a).toLowerCase().indexOf(q)>=0})}
function bkPrev(id){var on=RQ&&RQ.preview&&RQ.list[0].id==id;if(on)raStop();else raPlay([bkOf(id)],0,"book","b"+id,S.bk[id]||0,true);draw()}
function bkPick(id){sel.bid=id;draw()}
function bkQ(v){sel.bq=v;var el=$id("bsr");if(el)el.innerHTML=bkRows()}
function bkRows(){var L=bkFind(),q=(sel.bq||"").trim();return(L.length?'<div class="list">'+L.map(function(b){var on=RQ&&RQ.preview&&RQ.list[0].id==b.id,sl=sel.bid==b.id||(!sel.bid&&b.id==AUD.books[0].id);return'<div class="li" style="cursor:default"><button style="flex:1;text-align:left;background:none;border:0;padding:0;color:inherit;font:inherit" onclick="bkPick(\''+b.id+'\')"><span class="lt">'+esc(b.t)+(sl?' ✓':'')+'</span><br><small>'+esc(b.a)+' · excerpt '+mmss(b.d)+(S.bk[b.id]?' · resume '+mmss(S.bk[b.id]):'')+'</small></button><button aria-label="'+(on?"Stop":"Preview")+' '+esc(b.t)+'" onclick="bkPrev(\''+b.id+'\')">'+(on?"⏹":"▶")+'</button></div>'}).join("")+'</div>':'<small>No matches on the bundled shelf.</small>')+
 (q?'<div class="list" style="margin-top:10px"><a class="li" href="https://librivox.org/search?q='+encodeURIComponent(q)+'&search_form=advanced" target="_blank" rel="noopener"><span class="lic">🔎</span><span class="ltx"><span class="lt">Search LibriVox for “'+esc(q)+'”</span></span><span class="lv">↗</span></a><a class="li" href="https://archive.org/search?query='+encodeURIComponent(q)+'&and[]=mediatype%3A%22audio%22" target="_blank" rel="noopener"><span class="lic">🏛</span><span class="ltx"><span class="lt">Search the Internet Archive</span></span><span class="lv">↗</span></a></div>':"")}
function bookPanel(){return'<div class="card"><small>Audiobooks · sample shelf of LibriVox public-domain recordings (first minutes of each book). The iPhone app searches the full Voxglass catalog.</small><input type="search" placeholder="Find a title or author" value="'+esc(sel.bq)+'" oninput="bkQ(this.value)" aria-label="Search audiobooks" style="margin-top:8px"></div>'+prevBar()+'<div id="bsr" style="margin-top:10px">'+bkRows()+'</div>'+'<small class="gf">Speed, 15 second skips, bookmarks and a sleep timer are in the player once you start. Resume position is remembered per book.</small>'}
/* podcasts */
function podQ(v){sel.pq=v;var el=$id("psr");if(el)el.innerHTML=podRows()}
function podPick(id){sel.pod=id;draw()}
function podRows(){var q=(sel.pq||"").toLowerCase().trim(),L=AUD.pods.filter(function(p){return!q||(p.t+" "+p.a+" "+p.g).toLowerCase().indexOf(q)>=0});
 return L.length?'<div class="list">'+L.map(function(p){return'<div class="li" style="cursor:default"><button style="flex:1;text-align:left;background:none;border:0;padding:0;color:inherit;font:inherit" onclick="podPick('+p.id+')"><span class="lt">'+esc(p.t)+(sel.pod==p.id?' ✓':'')+'</span><br><small>'+esc(p.a)+' · '+esc(p.g)+'</small></button><a class="btn" href="'+esc(p.u)+'" target="_blank" rel="noopener" aria-label="Open '+esc(p.t)+' in Apple Podcasts">↗</a></div>'}).join("")+'</div>':'<small>No matches. The iPhone app searches all of Apple Podcasts.</small>'}
function podPanel(){return'<div class="card"><small>Podcasts · a starter list from Apple Podcasts. The iPhone app searches the full directory and plays episodes with Ponumika’s own controls; here, ↗ opens the show in Apple Podcasts.</small><input type="search" placeholder="Search shows, hosts or topics" value="'+esc(sel.pq)+'" oninput="podQ(this.value)" aria-label="Search podcasts" style="margin-top:8px"></div><div id="psr" style="margin-top:10px">'+podRows()+'</div>'}
var _auLabel=auLabel;auLabel=function(){var a=sel.au;if(a=="music")return"♪ "+(RQ&&RQ.kind=="music"?RQ.list[RQ.i].t:"Music");if(a=="book")return"📖 "+bkOf(sel.bid).t;if(a=="pod"){var p=AUD.pods.find(function(x){return x.id==sel.pod});return"🎙 "+(p?p.t:"podcast")}return _auLabel()};
