const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:390,height:844}})).newPage();p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto('http://localhost:8766/index.html');await p.waitForTimeout(1500);const ev=f=>p.evaluate(f);
await ev(()=>{S.hist=[];S.cfg={};S.custom=[];S.cal=[];calTab();cuForm()});
await p.fill('#cun','Judo');await p.screenshot({path:'shots/f1.png'});
await p.click('#sheet button.pri:text-is("Save")');await p.waitForTimeout(200);
console.log('unscheduled',await ev(()=>[S.custom.length,S.cal.length]));
await ev(()=>{cuList()});await p.screenshot({path:'shots/f2.png'});
await ev(()=>cuForm(S.custom[0].id));await p.click('text=Schedule this activity');await p.waitForTimeout(150);
await p.click('.seg button:has-text("Weekly")');await p.check('label:has-text("Monday") input');await p.check('label:has-text("Friday") input');
await p.screenshot({path:'shots/f3.png'});
await p.click('#sheet button.pri:text-is("Save")');await p.waitForTimeout(200);
console.log('sched',await ev(()=>[S.cal.length,S.cal[0].act==S.custom[0].id,S.cal[0].days.join()]));
await ev(()=>cuForm(S.custom[0].id));console.log('reopen',await ev(()=>[CU.sch&&CU.sch.days.join(),schTxt(CU.sch)]));
await p.click('text=Schedule this activity');await p.click('text=Remove schedule');await p.click('#sheet button.pri:text-is("Save")');await p.waitForTimeout(200);
console.log('removed',await ev(()=>S.cal.length));
// calendar form replaces for custom
await ev(()=>{calNew();EV.act=S.custom[0].id;evSave();calNew();EV.act=S.custom[0].id;EV.time='09:00';evSave()});
console.log('single',await ev(()=>S.cal.length));
await b.close()})()
