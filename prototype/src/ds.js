/* Ponumika design system, runtime snapping. Legacy screens set sizes, radii and heights
   inline in many places; this assigns each element a token class (data-t, data-r, data-h)
   as it is rendered, so the CSS tokens in ds.css are the single source of truth. */
(function(){
if(document.getElementById("dev")||document.getElementById("wv"))return; // the watch has its own tokens
var TXT=/[A-Za-z0-9]/;
function own(e){for(var n=e.firstChild;n;n=n.nextSibling)if(n.nodeType==3&&TXT.test(n.nodeValue))return true;return false}
function one(e){
 if(e.nodeType!=1||e.closest("svg,.buddy,.tfg,.hfg,script,style"))return;
 var c=getComputedStyle(e),r=e.getBoundingClientRect(),tag=e.tagName;
 if(c.display=="none"||!r.width)return;
 if(own(e)){var fs=parseFloat(c.fontSize),t=null;
  if(tag=="H1")t="title";else if(tag=="H2")t=e.closest(".hero,.grt,.cmhero,.ophead")?"title":"cap";else if(fs>=40)t=null;
  else if(fs<=14.9)t="cap";else if(fs<=21.9)t="body";else t=(e.closest(".big,.mpi"))?null:"title";
  if(t)e.dataset.t=t}
 var rd=parseFloat(c.borderTopLeftRadius)||0,bl=parseFloat(c.borderBottomLeftRadius)||0,w=r.width,h=r.height;
 if(rd>0&&c.borderTopLeftRadius.indexOf("%")<0&&Math.min(w,h)>=14){
  var k;if(Math.abs(bl-rd)>2)k="sheet";
  else if(Math.abs(w-h)<4&&rd>=w/2-1)k=null;                      // circle
  else if(rd>=h/2-1&&/(^| )(cmgo|cmpz|opgo)( |$)/.test(e.className))k="pill";
  else if(rd>=h/2-1&&h<=46&&(tag!="BUTTON"||/(^| )(chip|dchip|dc)( |$)/.test(e.className)))k="pill";
  else k=Math.min(w,h)<=72?"ctl":"card";
  if(k)e.dataset.r=k}
 if(tag=="BUTTON"&&!e.closest("#tb")&&w>=100&&h>=30&&h<=120&&!/(^| )(tile|tf|cuf|cd|dc|li|ib|tx|tbb)( |$)/.test(e.className)&&!e.closest(".seg,.cgr,.cug")){
  e.dataset.h=/(^| )(pri|hgo|cmgo|cmpz)( |$)/.test(e.className)?"cta":"ctl"}
 else if(tag=="BUTTON"&&(/(^| )(ib|tx|dc)( |$)/.test(e.className)||e.closest(".seg")))e.dataset.h="cmp";
}
function walk(n){if(n.nodeType!=1)return;one(n);var a=n.querySelectorAll("*");for(var i=0;i<a.length;i++)one(a[i])}
var q=[],raf=0;
function flush(){raf=0;var l=q;q=[];l.forEach(function(n){if(n.isConnected)walk(n)})}
new MutationObserver(function(ms){ms.forEach(function(m){m.addedNodes.forEach(function(n){if(n.nodeType==1)q.push(n)})});if(!raf)raf=requestAnimationFrame(flush)}).observe(document.body,{childList:true,subtree:true});
window.dsApply=function(){walk(document.body)};
dsApply();
})();
