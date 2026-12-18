const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),ctx=await b.newContext({viewport:{width:390,height:844}}),p=await ctx.newPage();p.on('pageerror',e=>console.log('ERR',e.message));
const URL='http://localhost:8766/index.html';
const AUD=()=>p.evaluate(()=>{const bad={ov:{},rad:{},fs:{}};const L=[];
 document.querySelectorAll('#app *,#sheet *,.sheet *').forEach(e=>{if(e.closest('svg,.buddy,#wside'))return;const r=e.getBoundingClientRect();if(!r.width||!r.height)return;const c=getComputedStyle(e);if(c.display=='none'||c.visibility=='hidden'||c.opacity==0)return;
 if(![...e.childNodes].some(x=>x.nodeType==3&&x.textContent.trim()))return;
 const pr=e.parentElement.getBoundingClientRect();
 if(r.right>innerWidth+2||r.left<-2)bad.ov['offscreen '+(e.className||e.tagName)+' "'+e.textContent.trim().slice(0,16)+'"']=1;
 if(e.scrollWidth>e.clientWidth+3&&c.overflow!='visible'&&c.display!='inline')bad.ov['clip-x '+(e.className||e.tagName)+' "'+e.textContent.trim().slice(0,16)+'"']=1;
 if(e.scrollHeight>e.clientHeight+3&&(c.overflow=='hidden'||c.overflowY=='hidden')&&c.display!='inline'&&!c.webkitLineClamp)bad.ov['clip-y '+(e.className||e.tagName)+' "'+e.textContent.trim().slice(0,16)+'"']=1;
 L.push([e,r])});
 for(let i=0;i<L.length;i++)for(let j=i+1;j<L.length;j++){const [a,ra]=L[i],[b,rb]=L[j];if(a.contains(b)||b.contains(a))continue;const ix=Math.min(ra.right,rb.right)-Math.max(ra.left,rb.left),iy=Math.min(ra.bottom,rb.bottom)-Math.max(ra.top,rb.top);if(ix>6&&iy>6&&iy>0.5*Math.min(ra.height,rb.height)&&ix>0.3*Math.min(ra.width,rb.width)){bad.ov['overlap "'+a.textContent.trim().slice(0,14)+'" x "'+b.textContent.trim().slice(0,14)+'"']=1}}
 return bad});
const seen={};const rep=(n,b)=>{for(const t of ['ov']){for(const k in b[t]){const key=t+':'+k;(seen[key]=seen[key]||[]).push(n)}}};
await p.goto(URL);await p.waitForTimeout(1500);await p.evaluate(()=>{S.hist=[];S.cfg={};S.custom=[];S.cal=[];save()});
const tabs=await p.evaluate(()=>[...document.querySelectorAll('#tb button')].map((_,i)=>i));
let n=0;
for(const t of tabs){
 await p.goto(URL);await p.waitForTimeout(900);await p.evaluate(i=>document.querySelectorAll('#tb button')[i].click(),t);await p.waitForTimeout(400);
 rep('tab'+t,await AUD());await p.screenshot({path:'shots/c_'+t+'.png'});
 const N=await p.evaluate(()=>[...document.querySelectorAll('#app [onclick], #app button')].filter(e=>!e.closest('#tb')&&e.getBoundingClientRect().width>0).length);
 for(let j=0;j<Math.min(N,40);j++){
  await p.goto(URL);await p.waitForTimeout(700);await p.evaluate(i=>document.querySelectorAll('#tb button')[i].click(),t);await p.waitForTimeout(250);
  const ok=await p.evaluate(j=>{const l=[...document.querySelectorAll('#app [onclick], #app button')].filter(e=>!e.closest('#tb')&&e.getBoundingClientRect().width>0);const e=l[j];if(!e)return null;const tx=(e.textContent||'').trim().slice(0,20);if(/Start|Delete|Remove|Clear|Reset/i.test(tx))return null;e.click();return tx||'?'},j);
  if(!ok)continue;await p.waitForTimeout(450);n++;const a=await AUD();rep('t'+t+'.'+j+'('+ok+')',a);await p.screenshot({path:'shots/c_'+t+'_'+j+'.png'});
 }}
console.log('states',n);for(const k of Object.keys(seen).sort())console.log(k,'|',seen[k].length,seen[k].slice(0,3).join(' '));
await b.close()})()
