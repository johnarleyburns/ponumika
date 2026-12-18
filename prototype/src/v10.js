/* ===== v10: libraries on the More page: music, audiobooks, podcasts, strength (exercises, routines), yoga (poses, routines); add from local files ===== */
var LB0=null,LBQ="",LBK="",LBF="all",LBM="items",LBR=null,LBPK=false;
function lbS(){if(!S.lib)S.lib={};var l=S.lib;l.hide=l.hide||{};l.fav=l.fav||{};l.xr=l.xr||[];l.yr=l.yr||[];l.loc=l.loc||[];return l}
function lbBase(){if(!LB0&&AUD.music.length)LB0={music:AUD.music.slice(),books:AUD.books.slice(),pods:AUD.pods.slice(),ex:DBL.slice()};return LB0}
function lbApply(){var b=lbBase();if(!b)return;var h=lbS().hide,f=function(x){return!h[x.id]};AUD.music=b.music.filter(f);AUD.books=b.books.filter(f);AUD.pods=b.pods.filter(f);DBL=b.ex.filter(f)}
/* local files live in IndexedDB on this device only */
function idb(fn){return new Promise(function(ok,no){try{var r=indexedDB.open("clad5f",1);r.onupgradeneeded=function(){r.result.createObjectStore("f")};r.onsuccess=function(){var d=r.result,tx=d.transaction("f","readwrite"),st=tx.objectStore("f"),q=fn(st);tx.oncomplete=function(){ok(q&&q.result)};tx.onerror=no}; r.onerror=no}catch(e){no(e)}})}
function lbAddLocal(it,url){var b=lbBase();if(!b)return;it.f=url;it.local=1;(it.k=="books"?b.books:b.music).unshift(it)}
function lbRestore(){var l=lbS().loc;l.forEach(function(it){idb(function(st){return st.get(it.id)}).then(function(bl){if(bl)lbAddLocal(it,URL.createObjectURL(bl))}).then(lbApply).catch(function(){})})}
(function wait(){if(AUD.music.length){lbBase();lbRestore();lbApply()}else setTimeout(wait,400)})();
var LBD={
 music:{t:"Music library",key:"music",row:function(x){return[x.t,(x.a||"")+(x.al?" · "+x.al:"")+" · "+(x.lic||"")]}},
 books:{t:"Audiobook library",key:"books",row:function(x){return[x.t,(x.a||"")+" · "+(x.src||"")]}},
 pods:{t:"Podcasts",key:"pods",row:function(x){return[x.t,x.a+" · "+(x.g||"")]}},
 ex:{t:"Strength library",key:"ex",row:function(x){return[x.n,(x.d||[]).map(mname).join(", ")+" · "+x.eq+" · "+x.lv]}},
 yoga:{t:"Yoga library",key:"yoga",row:function(x){return[x.n,(x.sa||"")+" · "+(CATN[x.cat]||x.cat)]}}};
function lbItems(k){var b=lbBase();if(k=="yoga")return Object.keys(YA).map(function(i){var a=YA[i];return{id:i,n:a.n,sa:a.sa,cat:a.cat}}).sort(function(a,b){return a.n<b.n?-1:1});return b?b[LBD[k].key]:[]}
function lbHead(k){var d=LBD[k],two=k=="ex"||k=="yoga";return shHead(d.t)+(two?'<div id="lbm" style="display:flex;gap:6px;margin:4px 0 8px"></div>':'')}
function lbOpen(k){LBK=k;LBQ="";LBF="all";LBM="items";LBR=null;LBPK=false;lbDraw()}
function lbDraw(){var k=LBK,two=k=="ex"||k=="yoga",add=k=="music"||k=="books";
 sheet(lbHead(k)+'<div id="lbtop"></div><div id="lbl"></div><small id="lbn" style="display:block;margin:10px 2px"></small>');
 if(two){var tb=function(m,l){return'<button class="tx" style="padding:7px 14px;border-radius:14px;border:1px solid var(--line);font-size:14px;'+(LBM==m?'background:var(--tint,#d4efe9);font-weight:600':'')+'" onclick="LBM=\''+m+'\';LBR=null;lbDraw()">'+l+'</button>'};$id("lbm").innerHTML=tb("items",k=="ex"?"Exercises":"Poses")+tb("routines","Routines")}
 if(LBR)return lbBuild();
 if(two&&LBM=="routines")return lbRoutines();
 $id("lbtop").innerHTML=(add?'<button class="pri" style="width:100%;margin:2px 0 8px" onclick="lbSources()">+ Add '+(k=="music"?"music":"audiobooks")+'</button>':'')+'<input id="lbq" type="search" placeholder="Search" aria-label="Search" value="'+esc(LBQ)+'" oninput="LBQ=this.value;lbList()" style="width:100%;box-sizing:border-box;padding:10px 12px;border-radius:10px;border:1px solid var(--line);font:inherit;margin:2px 0 8px"><div id="lbf" style="display:flex;gap:6px;margin-bottom:8px"></div>';
 lbList()}
function lbF(f){LBF=f;lbList()}
function lbList(){var k=LBK,d=LBD[k],S1=lbS(),all=lbItems(k),q=LBQ.toLowerCase().trim(),canHide=k!="yoga",nh=all.filter(function(x){return S1.hide[x.id]}).length,nf=all.filter(function(x){return S1.fav[x.id]}).length,nv=all.length-nh;
 var L=all.filter(function(x){var r=d.row(x),hid=!!S1.hide[x.id];if(LBF=="hidden"?!hid:hid)return false;if(LBF=="fav"&&!S1.fav[x.id])return false;return!q||(r[0]+" "+r[1]).toLowerCase().indexOf(q)>=0});
 var tab=function(id,l){return'<button class="tx" style="padding:6px 10px;white-space:nowrap;font-size:13px;border-radius:14px;border:1px solid var(--line);'+(LBF==id?'background:var(--tint,#d4efe9);font-weight:600':'')+'" onclick="lbF(\''+id+'\')">'+l+'</button>'};
 $id("lbf").innerHTML=tab("all","In library · "+nv)+tab("fav","Favorites · "+nf)+(canHide?tab("hidden","Removed · "+nh):"");
 $id("lbl").innerHTML=L.length?'<div class="list">'+L.slice(0,80).map(function(x){var r=d.row(x),hid=!!S1.hide[x.id],fv=!!S1.fav[x.id],id=String(x.id).replace(/'/g,"");
  return'<div class="li" style="cursor:default"><span class="ltx"><span class="lt">'+esc(r[0])+'</span><small>'+esc(r[1])+'</small></span>'+(hid?'':'<button class="ib" aria-label="'+(fv?'Unfavorite':'Favorite')+'" onclick="lbFav(\''+id+'\')" style="font-size:20px;color:'+(fv?'#e0a100':'inherit')+'">'+(fv?'★':'☆')+'</button>')+(canHide?'<button class="tx" onclick="lbHide(\''+id+'\')">'+(hid?'Restore':'Remove')+'</button>':'')+'</div>'}).join("")+'</div>'+(L.length>80?'<small>Showing 80 of '+L.length+'. Search to narrow.</small>':''):'<p class="note" style="text-align:center;margin:18px 0">'+(LBF=="hidden"?"Nothing removed.":LBF=="fav"?"No favorites yet. Tap ☆.":"No matches.")+'</p>';
 $id("lbn").textContent=canHide?"Removing an item only hides it in Ponumika (mixes, suggestions and pickers). It is stored on this device and nothing is uploaded."+(k=="ex"?" Removed exercises are skipped when Ponumika builds a workout.":""):"Favorites are stored on this device."}
function lbFav(id){var f=lbS().fav;if(f[id])delete f[id];else f[id]=1;save();lbList()}
function lbHide(id){var h=lbS().hide;if(h[id])delete h[id];else{h[id]=1;delete lbS().fav[id]}save();lbApply();lbList()}
/* ---- add sources (music, audiobooks) ---- */
function lbSources(){var m=LBK=="music",net=function(ic,t,s){return'<div class="li" style="opacity:.75;cursor:default"><span class="lic">'+ic+'</span><span class="ltx"><span class="lt">'+t+'</span><small>'+s+'</small></span><span class="lv">iPhone app</span></div>'};
 sheet(shHead("Add "+(m?"music":"audiobooks"),"lbDraw()")+'<div class="list"><label class="li" style="cursor:pointer"><span class="lic">📁</span><span class="ltx"><span class="lt">Files on this device</span><small>Choose audio files from your drive. They stay on this device.</small></span><span class="lv">Choose</span><input type="file" accept="audio/*,.mp3,.m4a,.m4b,.flac,.ogg,.wav" multiple style="display:none" onchange="lbFiles(this.files)"></label>'+
 (m?net("🎼","Jamendo","Search Creative Commons tracks. License is kept for attribution.")+net("🍎","Apple Music","Add songs and playlists from your subscription with MusicKit."):net("🎧","LibriVox","Search free public-domain audiobooks and add whole books."))+'</div><small class="gf" style="display:block;margin:10px 2px">This web preview cannot reach outside websites, so '+(m?"Jamendo and Apple Music search":"LibriVox search")+' runs in the iPhone app. Local files work here. The app still needs no account and sends nothing to Parso.</small><div id="lbst"></div>')}
function lbFiles(fl){var m=LBK=="music",l=lbS(),n=0,list=[].slice.call(fl),st=function(t){var e=$id("lbst");if(e)e.textContent=t};
 (function next(){var f=list.shift();if(!f){save();lbApply();st(n+" added.");setTimeout(lbDraw,700);return}
  var id="loc_"+Date.now().toString(36)+Math.random().toString(36).slice(2,6),url=URL.createObjectURL(f),nm=f.name.replace(/\.[^.]+$/,"").replace(/[_]+/g," "),p=nm.split(" - "),a=new Audio();
  var fin=function(d){var it={id:id,k:m?"music":"books",t:p.length>1?p.slice(1).join(" - "):nm,a:p.length>1?p[0]:"Local file",f:"",d:Math.round(d||0),lic:"Local file",src:"Local file",al:"",ch:""};
   idb(function(s){return s.put(f,id)}).then(function(){l.loc.push({id:id,k:it.k,t:it.t,a:it.a,d:it.d,lic:"Local file",src:"Local file",al:"",ch:""});lbAddLocal(it,url);n++;next()}).catch(function(){st("Could not store "+f.name);next()})};
  a.preload="metadata";a.onloadedmetadata=function(){fin(a.duration)};a.onerror=function(){fin(0)};a.src=url})()}
/* ---- routines (strength and yoga) ---- */
function lbRoutines(){var y=LBK=="yoga",mine=y?lbS().yr:lbS().xr,built=y?YRT:PROG,row=function(t,sub,btns){return'<div class="li" style="cursor:default"><span class="ltx"><span class="lt">'+esc(t)+'</span><small>'+esc(sub)+'</small></span>'+btns+'</div>'},bt=function(l,f){return'<button class="tx" onclick="'+f+'">'+l+'</button>'};
 $id("lbtop").innerHTML='<button class="pri" style="width:100%;margin:2px 0 8px" onclick="lbNew()">+ Build my own routine</button>';
 $id("lbl").innerHTML='<h3 class="gh">My routines</h3>'+(mine.length?'<div class="list">'+mine.map(function(r,i){return row(r.n,r.items.length+" "+(y?"poses":"exercises"),bt("Edit","lbEdit("+i+")")+bt("Start","lbStart("+i+")")+bt("Delete","lbDel("+i+")"))}).join("")+'</div>':'<p class="note" style="margin:6px 2px 12px">None yet. Build one, or copy a built-in routine below.</p>')+
 '<h3 class="gh">Built-in routines</h3><div class="list">'+(y?built.map(function(r,i){return row(r.n,r.min+" min · "+r.lvl,bt("Copy","lbCopyY("+i+")")+bt("Start","lbStartB("+i+")"))}).join(""):PROG.map(function(p,i){return p.sessions.map(function(s,j){return row(p.n+(p.sessions.length>1?" · "+s.n:""),p.lv+" · "+s.items.length+" exercises",bt("Copy","lbCopyX("+i+","+j+")")+bt("Start","lbStartB("+i+","+j+")"))}).join("")}).join(""))+'</div>';
 $id("lbn").textContent="Routines are stored on this device."}
function lbNew(){LBR={i:-1,n:"",items:[]};lbDraw()}
function lbEdit(i){var y=LBK=="yoga",r=(y?lbS().yr:lbS().xr)[i];LBR={i:i,n:r.n,items:JSON.parse(JSON.stringify(r.items))};lbDraw()}
function lbDel(i){(LBK=="yoga"?lbS().yr:lbS().xr).splice(i,1);save();lbDraw()}
function lbCopyX(i,j){var p=PROG[i],s=p.sessions[j];lbS().xr.push({n:p.n+(p.sessions.length>1?" · "+s.n:"")+" (copy)",items:s.items.filter(function(x){return X(x.id)}).map(function(x){return{id:x.id,sets:x.sets,r0:(x.reps||x.rs||[8,8])[0],r1:(x.reps||x.rs||[8,8])[1]}})});save();lbDraw()}
function lbCopyY(i){var r=YRT[i],items=[];r.steps.forEach(function(s){if(s.p)items.push({p:s.p,h:s.h});else if(YFL[s.f])YFL[s.f].steps.forEach(function(q){if(YA[q.p||q.id])items.push({p:q.p||q.id,h:YA[q.p||q.id].hold||20})})});lbS().yr.push({n:r.n+" (copy)",items:items});save();lbDraw()}
function lbGo(id){closeSheet();setup(id)}
function lbStartB(i,j){if(LBK=="yoga"){yLoad(YRT[i].id);YP.rid=YRT[i].id}else loadProg(i,j||0);lbGo(LBK=="yoga"?"yoga":"str")}
function lbStart(i){if(LBK=="yoga"){var r=lbS().yr[i];YP.rid=null;YP.items=r.items.map(function(x){return{p:x.p,f:null,h:x.h,sd:"none",r:1,c:"",s:r.n}})}else{var r=lbS().xr[i];PL.items=r.items.filter(function(x){return X(x.id)}).map(function(x){var e=X(x.id);return{id:x.id,sets:x.sets,reps:[x.r0,x.r1],rest:e.mc=="compound"?120:75,u:e.cat=="stretching"?"s":undefined,done:[]}});PL.src="My routine · "+r.n}lbGo(LBK=="yoga"?"yoga":"str")}
/* builder */
function lbBuild(){var y=LBK=="yoga",R=LBR;
 if(LBPK){var q=LBQ.toLowerCase().trim(),all=y?lbItems("yoga"):DBL.slice(),d=y?LBD.yoga:LBD.ex,L=all.filter(function(x){var r=d.row(x);return!q||(r[0]+" "+r[1]).toLowerCase().indexOf(q)>=0}).slice(0,60);
  $id("lbtop").innerHTML='<button class="tx" onclick="LBPK=false;lbDraw()">‹ Back to routine</button><input id="lbq" type="search" placeholder="Search '+(y?"poses":"exercises")+'" value="'+esc(LBQ)+'" oninput="LBQ=this.value;lbBuild()" style="width:100%;box-sizing:border-box;padding:10px 12px;border-radius:10px;border:1px solid var(--line);font:inherit;margin:8px 0">';
  $id("lbl").innerHTML='<div class="list">'+L.map(function(x){var r=d.row(x);return'<button class="li" onclick="lbAddIt(\''+String(x.id).replace(/'/g,"")+'\')"><span class="ltx"><span class="lt">'+esc(r[0])+'</span><small>'+esc(r[1])+'</small></span><span class="lv">Add</span></button>'}).join("")+'</div>';var e=$id("lbq");if(e&&document.activeElement!==e){e.focus();e.setSelectionRange(e.value.length,e.value.length)}return}
 $id("lbtop").innerHTML='<button class="tx" onclick="LBR=null;lbDraw()">‹ Routines</button><input id="lbrn" placeholder="Routine name" value="'+esc(R.n)+'" oninput="LBR.n=this.value" style="width:100%;box-sizing:border-box;padding:10px 12px;border-radius:10px;border:1px solid var(--line);font:inherit;margin:8px 0">';
 var num=function(v,f,mn,mx){return'<input type="number" inputmode="numeric" min="'+mn+'" max="'+mx+'" value="'+v+'" onchange="'+f+'" style="width:54px;padding:6px;border-radius:8px;border:1px solid var(--line);font:inherit;text-align:center">'};
 $id("lbl").innerHTML=(R.items.length?'<div class="list">'+R.items.map(function(x,i){var nm=y?(YA[x.p]?YA[x.p].n:x.p):(X(x.id)?X(x.id).n:x.id),ctl=y?num(x.h,"lbSet("+i+",'h',this.value)",5,600)+' <small>sec</small>':num(x.sets,"lbSet("+i+",'sets',this.value)",1,10)+' <small>×</small> '+num(x.r0,"lbSet("+i+",'r0',this.value)",1,100)+' <small>reps</small>';
  return'<div class="li" style="cursor:default;flex-wrap:wrap"><span class="ltx" style="flex:1 1 100%"><span class="lt">'+(i+1)+". "+esc(nm)+'</span></span><span>'+ctl+'</span><button class="ib" aria-label="Move up" onclick="lbMv('+i+',-1)">↑</button><button class="ib" aria-label="Move down" onclick="lbMv('+i+',1)">↓</button><button class="tx" onclick="lbRm('+i+')">Remove</button></div>'}).join("")+'</div>':'<p class="note" style="text-align:center;margin:14px 0">No '+(y?"poses":"exercises")+' yet.</p>')+
 '<button class="pri" style="width:100%;margin:10px 0 6px;background:var(--card,#fff);color:inherit;border:1px solid var(--line)" onclick="LBPK=true;LBQ=\'\';lbBuild()">+ Add '+(y?"pose":"exercise")+'</button><button class="pri" style="width:100%" onclick="lbSave()">Save routine</button>'}
function lbAddIt(id){var y=LBK=="yoga";LBR.items.push(y?{p:id,h:(YA[id]&&YA[id].hold)||20}:{id:id,sets:3,r0:8,r1:8});LBPK=false;lbDraw()}
function lbSet(i,k,v){v=Math.max(1,parseInt(v,10)||1);var x=LBR.items[i];x[k]=v;if(k=="r0")x.r1=v}
function lbMv(i,d){var a=LBR.items,j=i+d;if(j<0||j>=a.length)return;var t=a[i];a[i]=a[j];a[j]=t;lbDraw()}
function lbRm(i){LBR.items.splice(i,1);lbDraw()}
function lbSave(){var l=lbS(),y=LBK=="yoga",a=y?l.yr:l.xr;if(!LBR.items.length)return;var r={n:(LBR.n||"").trim()||"My routine "+(a.length+1),items:LBR.items};if(LBR.i>=0)a[LBR.i]=r;else a.push(r);save();LBR=null;lbDraw()}
var _moreTab10=moreTab;moreTab=function(){_moreTab10();var h=document.querySelector("h1.lt");if(!h)return;
 var n=function(k){return lbItems(k).filter(function(x){return!lbS().hide[x.id]}).length};
 var g=grp("Your libraries",[li("🎵","Music library","Search and add from files, Jamendo, Apple Music",String(n("music")),"lbOpen('music')"),li("📖","Audiobook library","Add from files or LibriVox",String(n("books")),"lbOpen('books')"),li("🎙","Podcasts",null,String(n("pods")),"lbOpen('pods')"),li("🏋️","Strength library","Exercises and routines, build your own",String(n("ex")),"lbOpen('ex')"),li("🧘","Yoga library","Poses and routines, build your own",String(n("yoga")),"lbOpen('yoga')")]);
 var t=document.createElement("div");t.innerHTML=g;var nx=h.nextSibling;while(t.firstChild)h.parentNode.insertBefore(t.firstChild,nx)};
