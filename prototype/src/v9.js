/* ---- Today tiles: faceless animated stick figures; one activity at a time ---- */
var BDNF=false;
function tileFig(id){var f=BUD[id];if(!f)return"";var a=ART[id]||["#7ec8c8","#2a6f6f"],c=bdTint(a[0]),old=BDI,h="";BDI="#f4f9fa";BDNF=true;
 try{h=bdFig(f(c),c)}catch(e){h=""}BDI=old;BDNF=false;
 h=h.replace(/<text[\s\S]*?<\/text>/g,"");h=h.replace(/r="12.5" fill="#fff"/g,'r="12.5" fill="@@H"').replace(/fill="#fff"/g,'fill="rgba(255,255,255,.4)"').replace(/@@H/g,"rgba(12,28,38,.5)").replace(/fill="#eaf5fb"/g,'fill="rgba(255,255,255,.07)"');
 return'<span class="tfg buddy still" aria-hidden="true"><svg viewBox="0 0 160 128" preserveAspectRatio="xMidYMid meet">'+h+'</svg></span>'}
function actGroups(){var out=CATS.map(function(c){return'<h3 class="gh">'+c[0]+'</h3><div class="grid">'+c[1].map(function(id){var a=aOf(id),g=ART[id]||["#2a6f6f","#10303a"],live=busy()&&PARK.cur.id==id;
  return'<button class="tile tf" style="background:linear-gradient(180deg,'+g[0]+','+g[1]+')" onclick="setup(\''+id+'\')" aria-label="'+esc(a.n)+(live?', paused, tap to resume':'')+'">'+tileFig(id)+(live?'<i class="tpill">Paused</i>':'')+'<b>'+esc(a.n)+'</b></button>'}).join("")+'</div>'}).join("")+'<p class="note" style="text-align:center">Tips are general guidance, not medical advice.</p>';bdStyle();return out}
function busy(){return !!(run&&!run.fin&&run.parked&&PARK&&PARK.cur)}
var SWN=null;
function askSwitch(next,id){SWN=next;var o=PARK.cur,n=aOf(id)||{n:"this activity",e:""};
 sheet('<div class="grab"></div><div class="shh"><span></span><b>Activity in progress</b><button class="tx" onclick="closeSheet()">Cancel</button></div><p style="margin:6px 4px 14px">You have <b>'+esc(o.n)+'</b> paused at '+fmt(run.el)+'. Only one activity can run at a time. Do you want to stop it and start <b>'+esc(n.n)+'</b>? The time so far will not be saved.</p><button class="pri" onclick="closeSheet();resumeRun()">Resume '+esc(o.n)+'</button><button class="card" style="width:100%;margin-top:10px;padding:16px;font-weight:700;color:var(--bad)" onclick="swGo()">Stop '+esc(o.n)+' and start '+esc(n.n)+'</button>')}
function swGo(){var f=SWN;SWN=null;closeSheet();stop();run=null;PARK=null;mpUpd();if(f)f()}
var _setup9=setup;setup=function(id){if(busy()){if(PARK.cur.id==id){resumeRun();return}askSwitch(function(){_setup9(id)},id);return}_setup9(id)};
var _quick9=quick;quick=function(){if(busy()){if(PARK.cur.id==S.last.id){resumeRun();return}askSwitch(_quick9,S.last.id);return}_quick9()};
var _go9=go;go=function(){if(busy()){askSwitch(_go9,cur.id);return}_go9()};
