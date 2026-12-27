/* Sync 2026-12-27 with Cladiron 1.x: Race plan (Coach), Import history (Data), Apple Weather credit (About) */
var RGOALS=[["5k","5 km",5,8,1],["10k","10 km",10,14,1],["half","Half marathon",21.1,18,2],["mar","Marathon",42.2,31,2],["sprint","Sprint triathlon",0,8,1],["oly","Olympic triathlon",0,14,2]];
function rg(){var d=dp();d.race=d.race||{g:"10k",wk:12,lr:6};return d.race}
function rgOf(id){return RGOALS.filter(function(x){return x[0]==id})[0]||RGOALS[1]}
function racePlan(){var r=rg(),g=rgOf(r.g),n=Math.max(3,Math.min(30,r.wk)),tp=Math.min(g[4],n-2),cur=Math.max(3,r.lr),out=[];
 for(var i=1;i<=n;i++){var ph,lr;
  if(i>n-tp){ph="Taper";lr=Math.max(3,Math.round(cur*(i==n?.5:.7)*10)/10)}
  else if(i%4==0&&i<n-tp){ph="Lighter";lr=Math.round(cur*.8*10)/10}
  else{ph="Build";cur=Math.min(Math.max(g[3],cur),cur*1.1);cur=Math.round(cur*10)/10;lr=cur}
  out.push([i,ph,lr])}
 return out}
function racePage(){var r=rg(),g=rgOf(r.g),P=racePlan(),mx=Math.max.apply(null,P.map(function(x){return x[2]})),
 stp=function(k,v,lbl,u){return'<div class="rpst"><span>'+lbl+'</span><button class="ib" aria-label="Fewer" onclick="rgStep(\''+k+'\',-1)">−</button><b>'+v+(u||"")+'</b><button class="ib" aria-label="More" onclick="rgStep(\''+k+'\',1)">+</button></div>'};
 pg("Race plan","coachPage()",'<div class="cm">'+seg(RGOALS.slice(0,4).map(function(x){return[x[0],x[1].replace(" marathon","").replace("Half","Half")]}),r.g,"rgSet")+seg(RGOALS.slice(4).map(function(x){return[x[0],x[1]]}),r.g,"rgSet")+
  stp("wk",r.wk," weeks to race"," ").replace("<b>"+r.wk+" </b>","<b>"+r.wk+"</b>")+stp("lr",r.lr," longest run, last 30 days"," km")+'</div>'+
  grp("Your longest run each week",P.map(function(x){var w=Math.max(8,Math.round(x[2]/mx*100));return'<div class="li rprow"><span class="ltx"><span class="lt">Week '+x[0]+' · '+x[1]+'</span></span><span class="rpbar"><i class="rp'+x[1][0]+'" style="width:'+w+'%"></i></span><b>'+x[2]+' km</b></div>'}),(mx<g[3]*.9?"At this pace you reach "+mx+" km, short of the "+g[3]+" km a "+g[1].toLowerCase()+" plan builds to. Add weeks or start from a longer run. ":"")+"No run grows more than 10% past your longest run in the last 30 days. With less than 3 km on record a plan starts at 3 km. The last "+Math.min(g[4],P.length-2)+" week"+(Math.min(g[4],P.length-2)>1?"s":"")+" cut volume and keep the same intensity.")+
  grp("",[li("📚","The science","Four studies, each with its link","","rgSci()")],r.g=="sprint"||r.g=="oly"?"In the app a triathlon plan steps run, ride and swim the same way. The ride and swim step is a cautious default, not tested by the study.":"Race plans are built on the device from your own training. Nothing is sent anywhere."))}
function rgSet(v){rg().g=v;save();racePage()}
function rgStep(k,d){var r=rg();if(k=="wk")r.wk=Math.max(3,Math.min(30,r.wk+d));else r.lr=Math.max(3,Math.min(60,r.lr+d));save();racePage()}
function rgSci(){sheet(shHead("The science")+'<div class="list">'+[
 ["Longest step: no run more than 10% past your longest in 30 days","Frandsen et al. 2025, Br J Sports Med 59(17). Observational; applied to rides and swims as a cautious default.","10.1136/bjsports-2024-109380"],
 ["Taper: about half the volume, same intensity","Bosquet et al. 2007, Med Sci Sports Exerc 39(8). Two weeks with 41 to 60% less volume.","10.1249/mss.0b013e31806010e0"],
 ["Taper in endurance athletes, up to 21 days","Wang et al. 2023, PLoS One 18(5).","10.1371/journal.pone.0282838"],
 ["Half and full marathon: grow weekly distance and the long run","Doherty et al. 2020, J Sci Med Sport 23(2). Association, not cause.","10.1016/j.jsams.2019.09.013"],
 ["Marathon longest run of 31 km, mostly easy","Knopp et al. 2024, Sports Med Open 10(1). Describes common practice, not which plan works best.","10.1186/s40798-024-00717-5"]].map(function(c){return'<div class="li" style="align-items:flex-start"><span class="ltx"><span class="lt">'+c[0]+'</span><small>'+c[1]+' <a href="https://doi.org/'+c[2]+'" target="_blank" rel="noopener">doi.org/'+c[2]+'</a></small></span></div>'}).join("")+'</div>')}
var _coachS=coachPage;coachPage=function(){_coachS();var a=$id("app"),f=a.querySelector(".list .li");if(!f)return;var l=f.parentElement;l.insertAdjacentHTML("beforeend",li("🏁","Race plan","Build weeks to a 5 km, 10 km, half, marathon or triathlon","","racePage()"))};
/* Import history */
function impSheet(){sheet(shHead("Import history")+grp("",[li("🟧","Strava","Your account export (.zip)","","impGo('Strava')"),li("⌚","Garmin","Your account export (.zip)","","impGo('Garmin')"),li("📄","FIT, GPX or TCX files","From any device or app","","impGo('files')")],"Read on this device. Activities already here are matched by start time and skipped. Nothing is deleted or changed. Your files are not sent anywhere."))}
function impGo(k){var i=$id("impf");if(!i){i=document.createElement("input");i.type="file";i.id="impf";i.multiple=true;i.style.display="none";i.accept=".zip,.fit,.gpx,.tcx";i.onchange=function(){impDone(i.dataset.k,i.files);i.value=""};document.body.appendChild(i)}i.dataset.k=k;i.click()}
function impDone(k,f){if(!f||!f.length)return;var n=f.length,sz=0;for(var i=0;i<n;i++)sz+=f[i].size;sheet(shHead("Import history")+'<div class="cm" style="text-align:center;padding:12px"><p><b>'+n+' file'+(n>1?"s":"")+' chosen</b></p><p class="note">'+(sz/1024>1024?(sz/1048576).toFixed(1)+" MB":Math.ceil(sz/1024)+" KB")+' from '+esc(k=="files"?"your files":k)+'. The native app reads them here, adds new activities and skips ones you already have. The web prototype does not read them.</p><button class="cmgo" onclick="closeSheet()">Done</button></div>')}
var _dataS=dataPage;dataPage=function(){_dataS();var a=$id("app"),hs=a.querySelectorAll("h3.gh"),ex=null;hs.forEach(function(h){if(/^Export$/i.test(h.textContent.trim()))ex=h});if(ex)ex.insertAdjacentHTML("beforebegin",'<h3 class="gh">Import</h3><div class="list">'+li("⤵️","Import history","Strava, Garmin, FIT, GPX, TCX","","impSheet()")+'</div>')};
/* Apple Weather credit, required wherever weather data is shown */
var _aboutS=aboutPage;aboutPage=function(){_aboutS();if(window.AB_HTML)AB_HTML.Credits+='<div class="card"><h3 class="gh">Weather</h3><p class="note">Weather data from Apple Weather. <a href="https://weatherkit.apple.com/legal-attribution.html" target="_blank" rel="noopener">Other data sources</a></p></div>'};
