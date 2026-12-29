const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:390,height:844}})).newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto('http://localhost:8766/index.html');await p.waitForTimeout(1500);const ev=f=>p.evaluate(f);
await ev(()=>{S.hist=[];S.cfg={};home(true)});
// first time: setup page with checkbox
await ev(()=>setup('med',true));await p.waitForTimeout(200);console.log('first (More options page)',await ev(()=>[PAGE,!!document.querySelector('#remcb'),document.querySelector('#remcb').checked]));
await p.screenshot({path:'shots/s1.png'});
await ev(()=>{sel.min=15;draw()});await ev(()=>go());await p.waitForTimeout(400);
console.log('started',await ev(()=>[PAGE,!!run,sel.min,JSON.stringify(S.cfg.med&&S.cfg.med.sel.min),!!document.getElementById('actgear')]));
await p.screenshot({path:'shots/s2.png'});
// live changes
await ev(()=>actSet());await p.waitForTimeout(200);await p.screenshot({path:'shots/s3.png'});
await ev(()=>{setLen(5)});await p.waitForTimeout(200);console.log('len live',await ev(()=>[run.tot,sel.min]));
await ev(()=>{setAu('amb')});await p.waitForTimeout(500);console.log('au live',await ev(()=>[sel.au,run.mix===null,document.getElementById('au')&&document.getElementById('au').textContent]));
await ev(()=>{pick('amb','ocean')});await p.waitForTimeout(300);
// finish and restart: should bypass
await ev(()=>{done()});await p.waitForTimeout(300);await ev(()=>{run=null;PARK=null;home(true)});
await ev(()=>setup('med'));await p.waitForTimeout(400);console.log('one-tap start (no setup page)',await ev(()=>[PAGE,!!run,cur.id,sel.min,sel.au]));
await ev(()=>{stop();run=null;PARK=null;home(true);setupFull('med')});await p.waitForTimeout(200);console.log('force',await ev(()=>PAGE));
// opt out
await ev(()=>{SETREM=false;go()});await p.waitForTimeout(300);console.log('optout',await ev(()=>!!S.cfg.med));
await ev(()=>{stop();run=null;PARK=null;S.cfg={str:{sel:{min:40}}};moreTab();defSheet()});await p.screenshot({path:'shots/s4.png'});
console.log(errs.length?errs:'no errors');await b.close()})()
