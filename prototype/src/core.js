/* ===== Ponumika V5 · core: state, helpers, data loading ===== */
var ORD=["str","run","walk","cyc","row","swim","ell","stairs","box","dance","yoga","clean","laundry","yard","drive","study","read","tasks","med","cook","sleep"];
A=ORD.map(function(id){var a=A.find(function(x){return x.id==id});if(EX[id])a.ex=EX[id];return a});
A[0].ex=null;/* strength uses the planner, not fixed exercises */
var HRACT=["str","run","cyc","row","swim","ell","stairs","box","walk","dance"];
function isIv(){return !!cur&&(cur.id=="hiit"||!!(sel&&sel.iv))}
var YA={},YRT=[],YFL={},YREF={},YATTR="",AUD={books:[],music:[],pods:[]},DB={},DBL=[],EVD={patterns:{}},PROG=[],DATA="loading";
var EQL=[["barbell","Barbell"],["dumbbell","Dumbbell"],["machine","Machine"],["cable","Cable"],["body only","Body only"],["bands","Bands"],["kettlebells","Kettlebell"],["e-z curl bar","EZ bar"],["other","Other"]];
var S={last:{},hist:[],bk:{},bm:[],ls:{},pref:{tf:"full",vr:.95},hr:{max:190},eq:null,lp:null,unit:"lb"};
try{var _s=JSON.parse(localStorage.getItem("clad5"));if(_s)for(var _k in _s)S[_k]=_s[_k]}catch(e){}
S.pref=S.pref||{tf:"full",vr:.95};S.hr=S.hr||{max:190};S.bk=S.bk||{};S.bm=S.bm||[];S.ls=S.ls||{};S.unit=S.unit||"lb";S.hist=S.hist||[];S.last=S.last||{};
if(!S.eq)S.eq=EQL.map(function(x){return x[0]});
function save(){try{localStorage.setItem("clad5",JSON.stringify(S))}catch(e){}}
var $=function(h){document.getElementById("app").innerHTML=h};
var esc=function(t){return String(t==null?"":t).replace(/[&<>"]/g,function(c){return{"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;"}[c]})};
var cur=null,sel={},run=null,ac=null,mus=null,speed=1,sil=null;
var PL={items:[],src:"",goal:"hyp"};
function fmt(s){s=Math.max(0,Math.round(s));return String(Math.floor(s/60)).padStart(2,"0")+":"+String(s%60).padStart(2,"0")}
function lnk(u,t){return'<a href="'+esc(u)+'" target="_blank" rel="noopener noreferrer">'+esc(t)+'</a>'}
function srcLine(s){if(!s)return'<span style="color:var(--warm)">⚠ No source yet: general guidance</span>';
 var u=s[2]||(/doi (\S+)/.exec(s[1]||"")?"https://doi.org/"+/doi (\S+)/.exec(s[1])[1]:null);
 return'Source: '+(u?lnk(u,s[0]):esc(s[0]))+' ('+esc(s[1])+')'}
function X(id){return DB[id]}
function mname(m){return String(m).replace(/_/g," ")}
function load(){return Promise.all(["exercises","evidence","programs","yoga","audio"].map(function(n){return fetch("data/"+n+".json").then(function(r){if(!r.ok)throw 0;return r.json()})})).then(function(r){r[0].ex.forEach(function(e){DB[e.id]=e;DBL.push(e)});EVD=r[1];PROG=r[2];YA=r[3].poses||{};YRT=r[3].routines||[];YFL=r[3].flows||{};YREF=r[3].refs||{};YATTR=r[3].attr||"";AUD=r[4]||{books:[],music:[],pods:[]};DATA="ok"}).catch(function(){DATA="fail"})}
/* ===== audio engine (synthesized music, speech with ducking) ===== */
