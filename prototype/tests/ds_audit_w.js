const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:430,height:820}})).newPage();p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto('http://localhost:8766/watch.html');await p.waitForTimeout(2200);const ev=(f,a)=>p.evaluate(f,a);
await ev(()=>{S.hist=[];S.cal=[];S.cfg={};S.custom=[];save()});
const A=async n=>{const r=await ev(()=>{const o={fs:{},rad:{},bh:{}};document.querySelectorAll('#wv *').forEach(e=>{const c=getComputedStyle(e),r=e.getBoundingClientRect();if(!r.width||e.closest('svg'))return;const z=parseFloat(getComputedStyle(document.querySelector('#dev')).getPropertyValue('--z'))||1;if([...e.childNodes].some(x=>x.nodeType==3&&/[A-Za-z0-9]/.test(x.textContent))){const k=Math.round(parseFloat(c.fontSize)*10)/10;o.fs[k]=(o.fs[k]||0)+1}
const rd=c.borderTopLeftRadius;if(rd!='0px'&&r.width>30&&r.height>20)o.rad[rd]=(o.rad[rd]||0)+1;if(e.tagName=='BUTTON'&&r.width>40){const k=Math.round(r.height);o.bh[k]=(o.bh[k]||0)+1}});return o});console.log(n,'FS',JSON.stringify(r.fs),'RAD',JSON.stringify(r.rad),'BH',JSON.stringify(r.bh))};
const shot=async n=>{await p.waitForTimeout(250);await ev(()=>document.querySelector('#ban').classList.remove('on'));await p.screenshot({path:'shots/'+n+'.png',clip:{x:40,y:60,width:350,height:510}})};
await ev(()=>__w.app(0));await A('today');await shot('w1');
for(let i=1;i<5;i++){await ev(()=>__w.page(1));await A('pg'+i);await shot('w'+(i+1))}
await ev(()=>{__w.st.stack=[{id:'face'}];__w.ACT.pick({id:'yoga'})});await A('start-yoga');await shot('w6');
await ev(()=>{__w.st.stack=[{id:'face'}];__w.ACT.pick({id:'cyc'})});await A('start');await shot('w7');await p.click('[data-a=go]');await p.waitForTimeout(800);await A('run-metrics');await shot('w8');
await ev(()=>{__w.R.page=0;__w.render(true)});await A('run-ctl');await shot('w9');
await ev(()=>{__w.ACT.discard();__w.ACT.newev({s:new Date().toISOString().slice(0,10)})});await A('form');await shot('w10');
await ev(()=>{__w.st.stack=[{id:'face'},{id:'cal'}];__w.render(true)});await A('cal');await shot('w11');
await ev(()=>{__w.st.stack=[{id:'face'}];__w.render(true)});await shot('w12');
await b.close()})()
