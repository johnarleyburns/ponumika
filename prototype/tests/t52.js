const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:430,height:820}})).newPage();p.on('pageerror',e=>console.log('ERR',e.message));p.on('console',m=>{if(m.type()=='error')console.log('CE',m.text().slice(0,150))});
await p.goto('http://localhost:8766/watch.html');await p.waitForTimeout(2200);const ev=(f,a)=>p.evaluate(f,a);
await ev(()=>{S.hist=[];S.cal=[];S.cfg={};S.custom=[];save()});
const stk=()=>ev(()=>__w.st.stack.map(s=>s.id+(s.p&&s.p.pg!=null?':'+s.p.pg:'')).join('>'));
const clip={x:40,y:60,width:350,height:510};const shot=async n=>{await p.waitForTimeout(300);await ev(()=>document.querySelector('#ban').classList.remove('on'));await p.screenshot({path:'shots/'+n+'.png',clip})};
await p.click('[data-a=app]');console.log(await stk());
await ev(()=>__w.app(4));await p.click('[data-a=newact]');
await p.fill('.win','Tai chi');await p.click('[data-a=nlen]');await p.click('[data-a=nmode][data-v=o]');await shot('q1');await p.click('[data-a=back]');
await p.click('[data-a=nsch]');await p.click('[data-a=nsave]');await p.waitForTimeout(300);
console.log('custom',await ev(()=>[S.custom[0].open,__w.FM.open,__w.FM.act==S.custom[0].id]),await stk());
await p.click('[data-a=frep][data-v=weekly]');await p.click('[data-a=fday][data-x="3"]');await shot('q2');await p.click('[data-a=fsave]');await p.waitForTimeout(300);
console.log('saved',await ev(()=>S.cal.map(e=>[e.open,e.rep,e.days.join()])),await stk());await shot('q3');
// month
await ev(()=>__w.app(1));await p.click('[data-a=cal]');await shot('q4');
// start the scheduled open-ended one now
await ev(()=>{S.cal[0].days=[0,1,2,3,4,5,6];S.cal[0].time=('0'+new Date().getHours()).slice(-2)+':00';save();__w.st.stack=[{id:'face'}];__w.app(1)});
await p.click('[data-a=ev]');await p.click('[data-a=pick]');await shot('q5');await p.click('[data-a=go]');await p.waitForTimeout(700);await shot('q6');
console.log('run',await ev(()=>[__w.R.open,__w.R.tot,__w.R.id]));
await ev(()=>__w.ACT.end());await p.click('[data-a=save]');await p.waitForTimeout(300);await shot('q7');
console.log('hist',await ev(()=>S.hist.map(h=>[h.id,h.min,h.open])));
await p.click('[data-a=finish]');
// sizes
for(const z of ['45','40']){await p.selectOption('#wsz',z);await p.waitForTimeout(300);await p.click('[data-a=app]');await shot('q8_'+z);await ev(()=>__w.st.stack=[{id:'face'}]);}
await b.close()})()
