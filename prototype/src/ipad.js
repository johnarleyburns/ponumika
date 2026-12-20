/* iPad support: device tab (a bezel around index.html?d=ipad), and the section list.
   Inside the iPad frame (html[data-dev=ipad]) the tab bar becomes a sidebar (ipad.css),
   and the preview-only Watch/iPad tabs are hidden: they are not part of the real app. */
var IPAD=document.documentElement.dataset.dev==="ipad";
TBI.cal=TBI.cal||TBI.act;
TBI.ipad=svgI('<rect x="5" y="3" width="14" height="18" rx="2.5"/><path d="M11 18h2"/>');
tbar=function(a){var el=$id("tb");if(!el){el=document.createElement("nav");el.id="tb";el.setAttribute("aria-label","Sections");document.body.appendChild(el)}
 var L=[["today","Today","home()"],["cal","Calendar","calTab()"]];
 if(!IPAD)L.push(["watch","Watch","watchTab()"],["ipad","iPad","ipadTab()"]);
 L.push(["prog","Progress","prog()"],["more","More","moreTab()"]);
 el.style.display="flex";
 el.innerHTML=(IPAD?'<div class="sbt">Ponumika</div>':'')+L.map(function(t){return'<button class="tbb'+(a==t[0]?" on":"")+'"'+(a==t[0]?' aria-current="page"':"")+' onclick="'+t[2]+'">'+TBI[t[0]]+'<span>'+NT(t[1])+'</span></button>'}).join("");
 $id("app").classList.add("hastb")}
var IPO="p";
function ipadTab(){if(!(run&&run.parked)){stop();run=null;mpUpd()}PAGE="ipad";tbar("ipad");
 $('<div class="ips"><div class="ipc"><div class="seg" role="group" aria-label="Orientation"><button id="ipp" onclick="ipadO(\'p\')">Portrait</button><button id="ipl" onclick="ipadO(\'l\')">Landscape</button></div><a class="tx" href="index.html?d=ipad" target="_blank" rel="noopener">Open full size ↗</a></div><div class="ipw" id="ipw"><div class="ipb" id="ipb"><iframe class="ipf" src="index.html?d=ipad" title="Ponumika on iPad"></iframe></div></div><p class="note" style="text-align:center">iPad layout: sidebar navigation, wider Today grid, centered sheets. Same data and features as the phone.</p></div>');
 ipadO(IPO)}
function ipadO(o){IPO=o;var b=$id("ipb"),w=$id("ipw");if(!b||!w)return;
 var W=o=="p"?820:1180,H=o=="p"?1180:820,pad=22,avail=Math.min(w.parentNode.clientWidth||innerWidth-32,1100),
 sc=Math.min(1,avail/(W+pad*2),(innerHeight-190)/(H+pad*2));if(sc<.2)sc=.2;
 b.style.width=(W+pad*2)+"px";b.style.height=(H+pad*2)+"px";b.style.transform="scale("+sc+")";
 w.style.width=((W+pad*2)*sc)+"px";w.style.height=((H+pad*2)*sc)+"px";
 var f=b.querySelector("iframe");f.style.width=W+"px";f.style.height=H+"px";
 ["p","l"].forEach(function(k){var e=$id("ip"+k);if(e){e.classList.toggle("on",k==o);e.setAttribute("aria-pressed",k==o)}})}
window.addEventListener("resize",function(){if(PAGE=="ipad")ipadO(IPO)});
