// Design-system audit. Usage: node tests/ds_audit.js [phone|ipad]   (server on :8766)
const {chromium}=require('playwright');
const dev=process.argv[2]||'phone', ipad=dev==='ipad';
const URL='http://localhost:8766/index.html'+(ipad?'?d=ipad':'');
const SCREENS=["home()","calTab()","prog()","moreTab()","settingsPage()","aboutPage()","setup('str')","setup('run')","setup('yoga')","setup('med')","setup('clean')","setup('study')","setup('drive')","setup('sleep')",
 "setup('run');lenSheet()","setup('run');audSheet()","setup('run');coachSheet()","setup('run');tipsSheet()","setup('run');hrSheet()","regSheet()","dataSheet()","setup('str');routineSheet&&routineSheet()"];
const ALLOWED_FS=ipad?[13,17,34]:[13,17,28];
(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:ipad?{width:820,height:1180}:{width:390,height:844}});
const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto(URL);await p.waitForTimeout(1200);
const out={fs:{},rad:{},h:{}};
for(const s of SCREENS){try{await p.evaluate(s);}catch(e){errs.push(s+': '+e.message);continue}
 await p.waitForTimeout(350);
 const r=await p.evaluate(()=>{const o={fs:{},rad:{},h:{}};
  document.querySelectorAll('#app *,#sheet *').forEach(e=>{if(e.closest('svg,.buddy,.tfg,.hfg,#wside,.pie,.big'))return;const rc=e.getBoundingClientRect();if(!rc.width||!rc.height)return;const c=getComputedStyle(e);if(c.display=='none'||c.visibility=='hidden')return;
   const lab=(e.tagName+'.'+(e.className&&e.className.baseVal===undefined?String(e.className).split(' ')[0]:'')).slice(0,30);
   if([...e.childNodes].some(x=>x.nodeType==3&&x.textContent.trim())){const f=Math.round(parseFloat(c.fontSize));(o.fs[f]=o.fs[f]||{})[lab]=1}
   const rd=Math.round(parseFloat(c.borderTopLeftRadius)||0);if(rd>0&&Math.min(rc.width,rc.height)>=14&&!(Math.abs(rc.width-rc.height)<4&&rd>=rc.width/2-1)&&rd<rc.height/2-1)(o.rad[rd]=o.rad[rd]||{})[lab]=1;
   if(e.tagName=='BUTTON'&&!e.closest('#tb')&&rc.width>=100&&rc.height>=30){const h=Math.round(rc.height);(o.h[h]=o.h[h]||{})[lab]=1}});return o});
 for(const k of ['fs','rad','h'])for(const v in r[k]){out[k][v]=out[k][v]||{};Object.assign(out[k][v],r[k][v])}}
const show=(k,ok)=>{console.log('\n== '+k);Object.keys(out[k]).sort((a,b)=>a-b).forEach(v=>{const l=Object.keys(out[k][v]);console.log((ok&&ok.includes(+v)?'  ok ':'  !! ')+v+'  ('+l.length+') '+(ok&&ok.includes(+v)?'':l.slice(0,6).join(' ')))})};
show('fs',ALLOWED_FS);show('rad',[12,20]);show('h',[44,52,56]);console.log('\nerrors',errs);await b.close()})()
