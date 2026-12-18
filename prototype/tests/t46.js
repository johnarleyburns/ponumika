const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:430,height:820}})).newPage();p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto('http://localhost:8766/watch.html');await p.waitForTimeout(2200);const ev=f=>p.evaluate(f);
await ev(()=>{S.hist=[];S.cfg={};S.custom=[];S.cal=[];save()});
await ev(()=>{__w.ACT.newev({s:iso(new Date())});});
await p.click('[data-a=fpick]');await p.click('[data-a=aset][data-id=str]');await p.click('[data-a=froute]');await p.click('[data-a=rset][data-t=p]');
await p.click('[data-a=frep][data-v=daily]');await p.click('[data-a=fsave]');await p.waitForTimeout(300);
await p.click('[data-a=ev]');await p.click('[data-a=pick]');await p.waitForTimeout(300);
console.log(await ev(()=>[__w.st.stack.map(s=>s.id).join('>'),__w.st.stack[__w.st.stack.length-1].p.items.length]));
await p.click('[data-a=go]');await p.waitForTimeout(400);
console.log(await ev(()=>[__w.R.id,__w.R.items.length,__w.R.items[0].reps.join('-')]));
// calendar entry for yoga with phone-style cfg
await ev(()=>{__w.ACT.discard();S.cal=[{id:'y1',act:'yoga',title:'',time:'18:00',dur:30,rep:'daily',date:iso(new Date()),days:[],skip:[],from:iso(new Date()),cfg:{sum:'Sunrise',rid:'sunrise-salute',yp:YR('sunrise-salute').steps.map(x=>({p:x.p,f:x.f,h:x.h}))}}];save();__w.ACT.pick({id:'yoga',ev:'y1'})});
await p.click('[data-a=go]');await p.waitForTimeout(400);console.log(await ev(()=>[__w.R.id,__w.R.y.items.length,__w.R.y.items[0].n]));
await b.close()})()
