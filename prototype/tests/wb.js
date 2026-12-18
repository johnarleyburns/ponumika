const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:430,height:820}})).newPage();p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto('http://localhost:8766/watch.html');await p.waitForTimeout(2200);const ev=(f,a)=>p.evaluate(f,a);
await ev(()=>{S.hist=[];S.cal=[];S.cfg={};S.custom=[];save()});
const info=async n=>console.log(n,await ev(()=>{const w=document.querySelector('#wv');return w.scrollHeight+'/'+w.clientHeight}),await ev(()=>__w.st.stack.map(s=>s.id+(s.p&&s.p.pg!=null?':'+s.p.pg:'')).join('>')));
const shot=async n=>{await p.waitForTimeout(250);await ev(()=>document.querySelector('#ban').classList.remove('on'));await p.screenshot({path:'shots/'+n+'.png',clip:{x:40,y:60,width:350,height:510}})};
await info('face');await shot('b1');
await ev(()=>__w.page(1));await info('swipe left from face');await shot('b2');
// create events via UI
await p.click('[data-a=newev]');await p.click('[data-a=fsave]');await p.waitForTimeout(300);
await ev(()=>{const t=new Date(Date.now()+864e5);__w.st.stack=[{id:'face'},{id:'app',p:{pg:1}}];S.cal.push({id:'e2',act:'str',title:'',time:'07:30',dur:45,rep:'weekly',date:'2026-12-14',days:[0,1,2,3,4,5,6],note:'',skip:[],from:'2026-12-01'});save();__w.render(true)});
await shot('b3');await info('agenda');
// hold on first item
const box=await p.locator('.row.ev').first().boundingBox();await p.mouse.move(box.x+box.width/2,box.y+box.height/2);await p.mouse.down();await p.waitForTimeout(800);await p.mouse.up();await p.waitForTimeout(300);
await info('after hold');await shot('b4');
await p.click('[data-a=editev]');await p.waitForTimeout(200);await shot('b5');console.log('form',await ev(()=>__w.st.stack.map(s=>s.id).join('>')));
await ev(()=>{__w.st.stack=[{id:'face'},{id:'app',p:{pg:1}}];__w.render(true)});
const n0=await ev(()=>S.cal.length);
const bx=await p.locator('.row.ev').first().boundingBox();await p.mouse.move(bx.x+bx.width/2,bx.y+bx.height/2);await p.mouse.down();await p.waitForTimeout(800);await p.mouse.up();await p.waitForTimeout(200);
await p.click('[data-a=evdel]');await p.waitForTimeout(300);console.log('deleted',n0,'->',await ev(()=>S.cal.length),await ev(()=>__w.st.stack.map(s=>s.id).join('>')));
// tap opens detail
await ev(()=>{__w.st.stack=[{id:'face'},{id:'app',p:{pg:1}}];__w.render(true)});await p.click('.row.ev');await p.waitForTimeout(200);console.log('tap',await ev(()=>__w.st.stack.map(s=>s.id).join('>')));
for(const [id,k] of [['yoga','b6'],['cyc','b7'],['str','b8'],['med','b9']]){await ev(i=>{__w.st.stack=[{id:'face'}];__w.ACT.pick({id:i})},id);await p.waitForTimeout(500);await info('start '+id);await shot(k)}
await ev(()=>{__w.st.stack=[{id:'face'},{id:'app',p:{pg:0}}];__w.render(true)});await info('today');await shot('b10');
await b.close()})()
