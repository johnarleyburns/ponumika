/* ===== boxr.js: boxing routines. Amateur (default) and Pro, plus Custom. Round and rest always configurable.
   Amateur: 2 jump rope, 2 shadow, 4 heavy bag, 1 speed bag, 1 abs. Pro: every section doubled. 5 min warm-up and cool-down. ===== */
BXR=[{id:"am",n:"Amateur",s:[2,2,4,1,1],rt:120,rs:30},{id:"pro",n:"Pro",s:[4,4,8,2,2],rt:180,rs:60},{id:"custom",n:"Custom",s:null}];
(function(){var b=S.bx=S.bx||{};if(!b.v2){b.v2=1;b.r="am";b.rt=120;b.rs=30}if(b.wu==null)b.wu=300;if(b.cd==null)b.cd=300;if(!b.c)b.c=[2,2,4,1,1]})();
var BXW="Easy jog in place, arm circles, light shadow boxing. Build up slowly and loosen your shoulders and hips.",BXC="Walk it out. Slow breathing, then gentle stretches for shoulders, hips and calves.";
function bxR(){if(S.bx.r=="custom")return{id:"custom",n:"Custom",s:S.bx.c};return BXR.find(function(r){return r.id==S.bx.r})||BXR[0]}
function bxRounds(r){return r.s.reduce(function(a,b){return a+b},0)}
function bxSecs(r){var n=bxRounds(r);return(S.bx.wu||0)+(S.bx.cd||0)+n*S.bx.rt+Math.max(0,n-1)*S.bx.rs}
function bxMinOf(r){return Math.round(bxSecs(r)/60)}
function bxSteps(){var r=bxR(),N=bxRounds(r),out=[],t=0,g=0;
 if(S.bx.wu>0){out.push({type:"warm",t0:0,dur:S.bx.wu,n:"Warm-up",f:BXW,g:0,G:N});t+=S.bx.wu}
 r.s.forEach(function(cnt,si){for(var k=0;k<cnt;k++){g++;var S0=BXS[si];out.push({type:"work",t0:t,dur:S.bx.rt,si:si,n:S0.n,rd:k+1,rds:cnt,g:g,G:N,f:S0.f[k%S0.f.length]});t+=S.bx.rt;
  if(g<N){var nxs=k+1<cnt?si:si+1;while(nxs<r.s.length&&!r.s[nxs])nxs++;var nx=k+1<cnt?{n:S0.n,rd:k+2,rds:cnt}:{n:BXS[nxs].n,rd:1,rds:r.s[nxs]};out.push({type:"rest",t0:t,dur:S.bx.rs,si:si,n:"Rest",nx:nx,g:g,G:N});t+=S.bx.rs}}});
 if(S.bx.cd>0)out.push({type:"cool",t0:t,dur:S.bx.cd,n:"Cool-down",f:BXC,g:N,G:N});
 return out}
function bxCues(st){return st.map(function(s){var x=s.type=="work"?s.n+", round "+s.g+" of "+s.G+". "+s.f:s.type=="rest"?"Rest. Next up: "+s.nx.n+", round "+s.nx.rd+" of "+s.nx.rds+".":s.n+". "+s.f;return{t:s.t0,k:"round",x:x,s:null,skip:false,d:0}})}
function bxLab(n){return n.type=="work"?n.n+" · round "+n.rd+" of "+n.rds:n.type=="rest"?"Rest":n.n}
function bUpd(){var r=run,st=r.bs,e=$id;if(!st||!e("bhd"))return;var i=0;while(i<st.length-1&&r.el>=st[i+1].t0)i++;var s=st[i];
 if(i!=r.bi){r.bi=i;var w=s.type=="work";e("bsec").textContent=w?s.n.toUpperCase()+" · ROUND "+s.rd+" OF "+s.rds:s.type=="rest"?"REST":s.n.toUpperCase();
  e("bst").innerHTML=(s.type=="warm"||s.type=="cool")?"":w?'<b style="color:var(--warm)">Work</b>':s.type=="rest"?'<b style="color:var(--mut)">Rest · next: '+esc(s.nx.n)+'</b>':'<b style="color:var(--mut)">'+s.n+'</b>';
  e("cue").textContent=w?s.f:s.type=="rest"?"Breathe, shake out your hands and sip some water. Next: "+s.nx.n+", round "+s.nx.rd+" of "+s.nx.rds+".":s.f;
  e("bnx").innerHTML=st.slice(i+1,i+3).map(function(n){return'<div class="li"><span class="ltx"><span class="lt">'+esc(bxLab(n))+'</span><small>'+fmt(n.dur)+'</small></span></div>'}).join("")||'<div class="li"><span class="ltx"><small>Last one</small></span></div>';
  sfx(w?"bell3":"bell1")}
 var left=Math.max(0,s.t0+s.dur-r.el);e("bhd").textContent=fmt(left);e("bov").textContent=s.g&&(s.type=="work"||s.type=="rest")?"Round "+s.g+" of "+s.G+" overall":"";e("tm").textContent=fmt(r.tot-r.el);e("pg").style.width=Math.min(100,r.el/r.tot*100)+"%";
 if(s.type=="work"&&left<=10&&left>0&&s.dur>=30&&!r.b10[i]){r.b10[i]=1;sfx("clack")}mpUpd()}
function bxInfo(id){var r=id=="custom"?{s:S.bx.c}:BXR.find(function(x){return x.id==id}),n=bxRounds(r),rt=id=="custom"?S.bx.rt:S.bx.rt,tot=(S.bx.wu||0)+(S.bx.cd||0)+n*S.bx.rt+(n-1)*S.bx.rs;return n+" rounds · "+Math.round(tot/60)+" min · "+r.s.join("/")}
function mmLabel(s){return s==0?"Off":s>=60?(s%60?Math.floor(s/60)+":"+("0"+s%60).slice(-2)+" min":s/60+" min"):s+" sec"}
function boxBody(){var r=bxR(),cu=S.bx.r=="custom";
 return grp("Workout",[li("🥊","Routine",esc(bxInfo(S.bx.r)),esc(r.n),"bxSheet('r')"),li("⏱","Round time",null,mmLabel(S.bx.rt),"bxSheet('t')"),li("⏸","Rest between rounds",null,mmLabel(S.bx.rs),"bxSheet('s')"),li("🔥","Warm-up",null,mmLabel(S.bx.wu),"bxSheet('wu')"),li("🧊","Cool-down",null,mmLabel(S.bx.cd),"bxSheet('cd')")],"Amateur is the default. Pro doubles every section. Round time and rest are yours to set. Drills are standard gym practice, not from a trial.")+
 grp("Sections",BXS.map(function(s,i){return'<div class="li" style="cursor:default"><span class="lic" aria-hidden="true">'+s.e+'</span><span class="ltx"><span class="lt">'+esc(s.n)+'</span><small>'+r.s[i]+(r.s[i]==1?" round":" rounds")+'</small></span></div>'}))}
function bxStep(k,v){return'<div class="li" style="cursor:default"><span class="ltx"><span class="lt">Custom</span></span><span class="bxs"><button aria-label="Less" onclick="bxNudge(\''+k+'\',-1)">−</button><b>'+mmLabel(v)+'</b><button aria-label="More" onclick="bxNudge(\''+k+'\',1)">+</button></span></div>'}
var BXN={t:[15,30,600,"rt"],s:[5,10,180,"rs"],wu:[60,0,1200,"wu"],cd:[60,0,1200,"cd"]};
function bxNudge(k,d){var c=BXN[k];if(k=="c0"){return}var v=S.bx[c[3]]+d*c[0];S.bx[c[3]]=Math.max(c[1],Math.min(c[2],v));save();bxSheet(k);if(PAGE=="setup")draw();if(OPTON())optDraw()}
function OPTON(){return typeof OPTID!="undefined"&&OPTID&&document.querySelector("#sheet .ophead")}
function bxSheet(k){var h,o;
 if(k=="r"){h="Routine";o=BXR.map(function(r){return opt(esc(r.n),S.bx.r==r.id,"bxSet('r','"+r.id+"')",esc(bxInfo(r.id)))})}
 else if(k=="c"){h="Rounds";o=BXS.map(function(s,i){return'<div class="li" style="cursor:default"><span class="lic">'+s.e+'</span><span class="ltx"><span class="lt">'+esc(s.n)+'</span></span><span class="bxs"><button aria-label="Fewer" onclick="bxRd('+i+',-1)">−</button><b>'+S.bx.c[i]+'</b><button aria-label="More" onclick="bxRd('+i+',1)">+</button></span></div>'})}
 else if(k=="t"){h="Round time";o=[120,180].map(function(v){return opt(v/60+" minutes",S.bx.rt==v,"bxSet('t',"+v+")",v==180?"Pro round":"Amateur round")}).concat([bxStep("t",S.bx.rt)])}
 else if(k=="s"){h="Rest between rounds";o=[30,60].map(function(v){return opt(v==60?"1 minute":"30 seconds",S.bx.rs==v,"bxSet('s',"+v+")",v==60?"Pro rest":"Amateur rest")}).concat([bxStep("s",S.bx.rs)])}
 else{h=k=="wu"?"Warm-up":"Cool-down";o=[0,300,600].map(function(v){return opt(v?v/60+" minutes":"Off",S.bx[k]==v,"bxSet('"+k+"',"+v+")",v==300?"Default":"")}).concat([bxStep(k,S.bx[k])])}
 sheet(shHead(h)+'<div class="list" role="radiogroup">'+o.join("")+'</div>'+(k=="r"?'<div style="margin:10px 0"><button class="tx" onclick="bxSet(\'r\',\'custom\');bxSheet(\'c\')">Set rounds yourself</button></div>':""),function(){bxSheet(k)})}
function bxRd(i,d){S.bx.c[i]=Math.max(0,Math.min(12,S.bx.c[i]+d));if(!bxRounds({s:S.bx.c}))S.bx.c[i]=1;S.bx.r="custom";save();bxSheet("c");if(PAGE=="setup")draw();if(OPTON())optDraw()}
function bxSet(k,v){if(k=="r"){S.bx.r=v;var d=BXR.find(function(x){return x.id==v});if(d&&d.rt){S.bx.rt=d.rt;S.bx.rs=d.rs}}else if(k=="t")S.bx.rt=v;else if(k=="s")S.bx.rs=v;else S.bx[k]=v;save();if(k=="r"&&v=="custom")return;var op=OPTON();if(!op)closeSheet();if(PAGE=="setup")draw();if(op)optDraw()}
